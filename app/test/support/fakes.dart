import 'dart:async';

import 'package:app/domain/entities/answer_report.dart';
import 'package:app/domain/entities/app_failure.dart';
import 'package:app/domain/entities/assistant_question.dart';
import 'package:app/domain/entities/serial_device.dart';
import 'package:app/domain/repositories/assistant_repository.dart';
import 'package:app/domain/repositories/report_repository.dart';
import 'package:app/domain/repositories/serial_repository.dart';
import 'package:app/domain/repositories/settings_repository.dart';

class FakeSerialRepository implements SerialRepository {
  static const String marauderDeviceId = '1001';
  static const String unnamedDeviceId = '1002';

  final List<SerialDevice> devices;
  final List<String> sentCommands = [];

  final StreamController<String> _linesController =
      StreamController<String>.broadcast();
  bool _connected = false;

  FakeSerialRepository({List<SerialDevice>? devices})
      : devices = devices ??
            const [
              SerialDevice(
                id: marauderDeviceId,
                name: 'ESP32 Marauder',
                manufacturer: 'Espressif',
              ),
              SerialDevice(id: unnamedDeviceId),
            ];

  @override
  Future<List<SerialDevice>> listDevices() async {
    return List<SerialDevice>.of(devices);
  }

  @override
  Future<void> connect(SerialDevice device) async {
    final exists = devices.any((candidate) => candidate.id == device.id);
    if (!exists) {
      throw const SerialOpenFailure();
    }
    _connected = true;
  }

  @override
  Future<void> disconnect() async {
    _connected = false;
  }

  @override
  Future<void> send(String command) async {
    if (!_connected) {
      throw const SerialWriteFailure();
    }
    sentCommands.add(command);
    _emitFor(command);
  }

  @override
  Stream<String> watchLines() => _linesController.stream;

  void emitLine(String line) {
    _linesController.add(line);
  }

  void _emitFor(String command) {
    final normalized = command.trim().toLowerCase();
    if (normalized == 'help') {
      _linesController.add('Marauder v1.0.0');
      _linesController.add('Commands: scanap, stopscan, list -a, help');
      return;
    }
    if (normalized == 'scanap') {
      _linesController.add('Starting AP scan...');
      _linesController.add('BSSID  AA:BB:CC:DD:EE:FF  CH 6  RSSI -47  HomeWifi');
      _linesController.add('BSSID  11:22:33:44:55:66  CH 11  RSSI -72  GuestNet');
      return;
    }
    if (normalized == 'stopscan') {
      _linesController.add('Stopping scan...');
      _linesController.add('Scan stopped');
      return;
    }
    if (normalized == 'list -a') {
      _linesController.add('0  AA:BB:CC:DD:EE:FF  CH 6  RSSI -47  HomeWifi');
      _linesController.add('1  11:22:33:44:55:66  CH 11  RSSI -72  GuestNet');
      return;
    }
    _linesController.add('Unknown command: $command');
  }

  Future<void> dispose() async {
    await _linesController.close();
  }
}

class FakeAssistantRepository implements AssistantRepository {
  final List<AssistantQuestion> questions = [];
  final String answer;
  final Object? error;

  bool resetCalled = false;

  FakeAssistantRepository({this.answer = 'list -a', this.error});

  @override
  Future<String> ask(
    AssistantQuestion question, {
    required String apiKey,
  }) async {
    questions.add(question);
    final failure = error;
    if (failure != null) {
      throw failure;
    }
    return answer;
  }

  @override
  void resetConversation() {
    resetCalled = true;
  }
}

class FakeReportRepository implements ReportRepository {
  final List<AnswerReport> reports = [];
  Object? error;

  FakeReportRepository({this.error});

  @override
  Future<void> send(AnswerReport report) async {
    final failure = error;
    if (failure != null) {
      throw failure;
    }
    reports.add(report);
  }
}

class FakeSettingsRepository implements SettingsRepository {
  String? apiKey;
  String? languageCode;

  FakeSettingsRepository({this.apiKey, this.languageCode});

  @override
  Future<String?> loadApiKey() async => apiKey;

  @override
  Future<void> saveApiKey(String newApiKey) async {
    apiKey = newApiKey;
  }

  @override
  Future<void> removeApiKey() async {
    apiKey = null;
  }

  @override
  Future<String?> loadLanguage() async => languageCode;

  @override
  Future<void> saveLanguage(String code) async {
    languageCode = code;
  }
}
