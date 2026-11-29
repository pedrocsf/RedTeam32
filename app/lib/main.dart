import 'package:app/injection/app_dependencies.dart';
import 'package:app/red_team_app.dart';
import 'package:flutter/widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = AppDependencies.production();
  await dependencies.settingsController.load();
  runApp(RedTeamApp(dependencies: dependencies));
}
