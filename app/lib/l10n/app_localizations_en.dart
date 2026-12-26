// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'RedTeam32';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get scanDevices => 'Scan devices';

  @override
  String get scanningDevices => 'Scanning…';

  @override
  String get devicesTitleScanning => 'Looking for devices';

  @override
  String get devicesSubtitleScanning => 'Checking the USB ports right now.';

  @override
  String get devicesTitleEmpty => 'No devices found';

  @override
  String get devicesSubtitleEmpty =>
      'Connect the ESP32 with an OTG cable and scan again.';

  @override
  String get devicesTitleReady => 'Ready to connect';

  @override
  String get devicesSubtitleReady => 'Tap a device to open the console.';

  @override
  String get devicesTitleConnecting => 'Connecting';

  @override
  String get devicesSubtitleConnecting => 'Opening the serial port…';

  @override
  String get devicesTitleConnectFailed => 'Connection failed';

  @override
  String get devicesSubtitleConnectFailed =>
      'Could not open the serial port. Try again.';

  @override
  String get devicesTitleScanFailed => 'Scan failed';

  @override
  String get devicesSubtitleScanFailed =>
      'Something went wrong while listing devices.';

  @override
  String get unknownDevice => 'Device without a name';

  @override
  String get unknownManufacturer => 'Unknown manufacturer';

  @override
  String get connected => 'Connected';

  @override
  String get disconnected => 'Disconnected';

  @override
  String get assistant => 'Assistant';

  @override
  String get typeCommand => 'Type a command';

  @override
  String get send => 'Send';

  @override
  String get consoleEmptyHint =>
      'Commands you send and the device output appear here.';

  @override
  String get backToDevices => 'Back to devices';

  @override
  String get assistantTitle => 'Assistant';

  @override
  String get close => 'Close';

  @override
  String get modeExplain => 'Explain';

  @override
  String get modeBrief => 'Brief';

  @override
  String get modeCommandOnly => 'Command only';

  @override
  String get assistantEmpty =>
      'Ask about Marauder. The latest console lines are sent to Gemini along with your question.';

  @override
  String get assistantThinking => 'Thinking…';

  @override
  String get useCommand => 'Use command';

  @override
  String get cancel => 'Cancel';

  @override
  String get reportTitle => 'Report answer';

  @override
  String get reportHelper =>
      'The answer and the reason you pick are sent to the developer.';

  @override
  String get reportReasonOffensive => 'Offensive or hateful';

  @override
  String get reportReasonDangerous => 'Harmful or illegal';

  @override
  String get reportReasonIncorrect => 'Wrong or misleading';

  @override
  String get reportReasonOther => 'Something else';

  @override
  String get reportSubmit => 'Send report';

  @override
  String get reportSent => 'Answer reported.';

  @override
  String get assistantFieldHint => 'Ask a question';

  @override
  String get assistantNeedsApiKey =>
      'To use the assistant, add your Gemini API key.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get apiKeyLabel => 'Gemini API key';

  @override
  String get apiKeyHelper =>
      'Only needed for the assistant. Stored on this device.';

  @override
  String get apiKeyHint => 'Paste your key here';

  @override
  String get save => 'Save key';

  @override
  String get remove => 'Remove';

  @override
  String get showApiKey => 'Show API key';

  @override
  String get hideApiKey => 'Hide API key';

  @override
  String get apiKeySaved => 'API key saved.';

  @override
  String get apiKeyRemoved => 'API key removed.';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSystem => 'Use device language';

  @override
  String get languagePortuguese => 'Português (Brasil)';

  @override
  String get languageEnglish => 'English';

  @override
  String get aboutLabel => 'About';

  @override
  String get aboutText =>
      'Open-source tool for mobile pentesting with ESP32 and firmwares like Marauder, created by researchers at CERISE-UFG.';

  @override
  String get responsibleUseLabel => 'Responsible use';

  @override
  String get responsibleUseText =>
      'Use this tool only on networks and devices you own or have explicit permission to test.';

  @override
  String get failureSerialOpen => 'Could not open the serial port.';

  @override
  String get failureSerialWrite => 'Could not send the command.';

  @override
  String get failureConnectionLost => 'Connection to the device was lost.';

  @override
  String get failureMissingApiKey =>
      'The Gemini API key is not configured yet.';

  @override
  String get failureInvalidApiKey =>
      'The Gemini API key is invalid or expired.';

  @override
  String get failureNetwork =>
      'No internet connection. Check your network and try again.';

  @override
  String failureAssistantApi(String message) {
    return 'Gemini API error: $message';
  }

  @override
  String get failureReport => 'Could not send the report. Try again later.';

  @override
  String failureUnexpected(String message) {
    return 'Unexpected error: $message';
  }
}
