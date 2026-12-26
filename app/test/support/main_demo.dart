import 'package:app/injection/app_dependencies.dart';
import 'package:app/red_team_app.dart';
import 'package:flutter/widgets.dart';

import 'fakes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = AppDependencies(
    serialRepository: FakeSerialRepository(),
    assistantRepository: FakeAssistantRepository(),
    settingsRepository: FakeSettingsRepository(apiKey: 'demo'),
    reportRepository: FakeReportRepository(),
  );
  await dependencies.settingsController.load();
  runApp(RedTeamApp(dependencies: dependencies));
}
