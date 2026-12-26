import 'dart:convert';
import 'dart:io';

import 'package:app/domain/entities/app_failure.dart';
import 'package:app/domain/entities/language_preference.dart';
import 'package:app/domain/entities/report_reason.dart';
import 'package:app/injection/app_dependencies.dart';
import 'package:app/presentation/views/console_view.dart';
import 'package:app/presentation/views/report_dialog.dart';
import 'package:app/presentation/views/settings_view.dart';
import 'package:app/red_team_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

const Duration _scanDuration = Duration(milliseconds: 800);
const Duration _scanStep = Duration(milliseconds: 100);

Future<AppDependencies> _buildDependencies({
  FakeSettingsRepository? settings,
  FakeAssistantRepository? assistant,
  FakeSerialRepository? serial,
  FakeReportRepository? report,
}) async {
  final dependencies = AppDependencies(
    serialRepository: serial ?? FakeSerialRepository(),
    assistantRepository: assistant ?? FakeAssistantRepository(),
    settingsRepository: settings ?? FakeSettingsRepository(apiKey: 'demo'),
    reportRepository: report ?? FakeReportRepository(),
  );
  await dependencies.settingsController.load();
  return dependencies;
}

Future<void> _pumpApp(
  WidgetTester tester,
  AppDependencies dependencies, {
  Locale? locale,
}) async {
  if (locale != null) {
    tester.binding.platformDispatcher.localesTestValue = [locale];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);
  }
  await tester.pumpWidget(
    RedTeamApp(dependencies: dependencies),
  );
  await tester.pump();
}

Future<void> _pumpThroughScan(WidgetTester tester) async {
  var elapsed = Duration.zero;
  while (elapsed < _scanDuration) {
    await tester.pump(_scanStep);
    elapsed += _scanStep;
  }
  await tester.pump();
}

Future<void> _askAssistant(WidgetTester tester) async {
  await _pumpThroughScan(tester);
  await tester.tap(find.text('ESP32 Marauder'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Assistant'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField).last, 'a question');
  await tester.tap(find.byIcon(Icons.arrow_upward).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('devices listed in pt', (WidgetTester tester) async {
    final dependencies = await _buildDependencies(
      settings: FakeSettingsRepository(
        apiKey: 'demo',
        languageCode: LanguagePreference.portuguese.name,
      ),
    );
    await _pumpApp(tester, dependencies);
    await _pumpThroughScan(tester);
    expect(find.text('ESP32 Marauder'), findsOneWidget);
    expect(find.text('Dispositivo sem nome'), findsOneWidget);
    expect(find.text('Fabricante desconhecido'), findsOneWidget);
  });

  testWidgets('devices listed in en', (WidgetTester tester) async {
    final dependencies = await _buildDependencies(
      settings: FakeSettingsRepository(
        apiKey: 'demo',
        languageCode: LanguagePreference.english.name,
      ),
    );
    await _pumpApp(tester, dependencies);
    await _pumpThroughScan(tester);
    expect(find.text('ESP32 Marauder'), findsOneWidget);
    expect(find.text('Device without a name'), findsOneWidget);
    expect(find.text('Unknown manufacturer'), findsOneWidget);
  });

  testWidgets('unsupported locale falls back to English',
      (WidgetTester tester) async {
    final dependencies = await _buildDependencies(
      settings: FakeSettingsRepository(
        apiKey: 'demo',
        languageCode: LanguagePreference.system.name,
      ),
    );
    await _pumpApp(tester, dependencies, locale: const Locale('fr'));
    await _pumpThroughScan(tester);
    expect(find.text('Device without a name'), findsOneWidget);
    expect(find.text('Dispositivo sem nome'), findsNothing);
  });

  testWidgets('connecting opens console and sending shows the entry',
      (WidgetTester tester) async {
    final serial = FakeSerialRepository();
    final dependencies = await _buildDependencies(serial: serial);
    await _pumpApp(tester, dependencies);
    await _pumpThroughScan(tester);
    await tester.tap(find.text('ESP32 Marauder'));
    await tester.pumpAndSettle();
    expect(find.byType(ConsoleView), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'scanap');
    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('> scanap'), findsOneWidget);
    expect(serial.sentCommands, ['scanap']);
  });

  testWidgets('missing API key message in the assistant',
      (WidgetTester tester) async {
    final dependencies = await _buildDependencies(
      settings: FakeSettingsRepository(),
    );
    await _pumpApp(tester, dependencies);
    await _pumpThroughScan(tester);
    await tester.tap(find.text('ESP32 Marauder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Assistant'));
    await tester.pumpAndSettle();
    expect(
      find.text('To use the assistant, add your Gemini API key.'),
      findsOneWidget,
    );
  });

  testWidgets('use command fills input without sending',
      (WidgetTester tester) async {
    final serial = FakeSerialRepository();
    final assistant = FakeAssistantRepository(answer: 'scanap');
    final dependencies = await _buildDependencies(
      serial: serial,
      assistant: assistant,
    );
    await _pumpApp(tester, dependencies);
    await _pumpThroughScan(tester);
    await tester.tap(find.text('ESP32 Marauder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Assistant'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Command only'));
    await tester.pump();
    await tester.enterText(find.byType(TextField).last, 'give me a command');
    await tester.tap(find.byIcon(Icons.arrow_upward).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('Use command'));
    await tester.pumpAndSettle();
    expect(find.byType(ConsoleView), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      'scanap',
    );
    expect(serial.sentCommands, isEmpty);
  });

  testWidgets('reporting an answer opens the email and closes the dialog',
      (WidgetTester tester) async {
    final report = FakeReportRepository();
    final dependencies = await _buildDependencies(
      assistant: FakeAssistantRepository(answer: 'an answer'),
      report: report,
    );
    await _pumpApp(tester, dependencies);
    await _askAssistant(tester);
    await tester.tap(find.byIcon(Icons.flag_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open email'));
    await tester.pumpAndSettle();
    expect(report.reports, isEmpty);
    await tester.tap(find.text('Offensive or hateful'));
    await tester.pump();
    await tester.tap(find.text('Open email'));
    await tester.pumpAndSettle();
    expect(report.reports.single.answer, 'an answer');
    expect(report.reports.single.reason, ReportReason.offensive);
    expect(find.byType(ReportDialog), findsNothing);
  });

  testWidgets('a failed report keeps the dialog open',
      (WidgetTester tester) async {
    final dependencies = await _buildDependencies(
      assistant: FakeAssistantRepository(answer: 'an answer'),
      report: FakeReportRepository(error: const ReportFailure()),
    );
    await _pumpApp(tester, dependencies);
    await _askAssistant(tester);
    await tester.tap(find.byIcon(Icons.flag_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Something else'));
    await tester.pump();
    await tester.tap(find.text('Open email'));
    await tester.pumpAndSettle();
    expect(find.byType(ReportDialog), findsOneWidget);
    expect(
      find.text('Could not open an email app. Write to pedroferreira.cybersec@gmail.com.'),
      findsOneWidget,
    );
  });

  testWidgets('settings language change switches UI',
      (WidgetTester tester) async {
    final dependencies = await _buildDependencies(
      settings: FakeSettingsRepository(
        apiKey: 'demo',
        languageCode: LanguagePreference.english.name,
      ),
    );
    await _pumpApp(tester, dependencies);
    await _pumpThroughScan(tester);
    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsView), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    await tester.tap(find.text('Português (Brasil)'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Idioma'), findsOneWidget);
    expect(find.text('Language'), findsNothing);
  });

  test('arb files have identical keys', () {
    final english = _readArb('en');
    final portuguese = _readArb('pt');
    final englishKeys = english.keys.where((key) => !key.startsWith('@')).toSet();
    final portugueseKeys =
        portuguese.keys.where((key) => !key.startsWith('@')).toSet();
    expect(englishKeys.difference(portugueseKeys), isEmpty);
    expect(portugueseKeys.difference(englishKeys), isEmpty);
    expect(englishKeys, isNotEmpty);
  });
}

Map<String, dynamic> _readArb(String code) {
  final file = File('lib/l10n/app_$code.arb');
  final content = file.readAsStringSync();
  return jsonDecode(content) as Map<String, dynamic>;
}
