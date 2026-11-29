import 'package:app/injection/app_dependencies.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/presentation/theme/app_theme.dart';
import 'package:app/presentation/views/devices_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class RedTeamApp extends StatelessWidget {
  final AppDependencies dependencies;

  const RedTeamApp({super.key, required this.dependencies});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: dependencies.settingsController,
      builder: (context, child) {
        return MaterialApp(
          title: 'RedTeam32',
          theme: AppTheme.dark,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.dark,
          debugShowCheckedModeBanner: false,
          locale: dependencies.settingsController.locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        );
      },
      child: DevicesView(
        devicesController: dependencies.createDevicesController(),
        settingsController: dependencies.settingsController,
        dependencies: dependencies,
      ),
    );
  }
}
