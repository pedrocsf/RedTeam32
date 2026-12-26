import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'RedTeam32'**
  String get appTitle;

  /// Tooltip for the settings button
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTooltip;

  /// Button label that scans for USB serial devices
  ///
  /// In en, this message translates to:
  /// **'Scan devices'**
  String get scanDevices;

  /// Button label shown while scanning for devices
  ///
  /// In en, this message translates to:
  /// **'Scanning…'**
  String get scanningDevices;

  /// Title shown while scanning for devices
  ///
  /// In en, this message translates to:
  /// **'Looking for devices'**
  String get devicesTitleScanning;

  /// Subtitle shown while scanning for devices
  ///
  /// In en, this message translates to:
  /// **'Checking the USB ports right now.'**
  String get devicesSubtitleScanning;

  /// Title shown when no devices were found
  ///
  /// In en, this message translates to:
  /// **'No devices found'**
  String get devicesTitleEmpty;

  /// Subtitle shown when no devices were found
  ///
  /// In en, this message translates to:
  /// **'Connect the ESP32 with an OTG cable and scan again.'**
  String get devicesSubtitleEmpty;

  /// Title shown when devices are available
  ///
  /// In en, this message translates to:
  /// **'Ready to connect'**
  String get devicesTitleReady;

  /// Subtitle shown when devices are available
  ///
  /// In en, this message translates to:
  /// **'Tap a device to open the console.'**
  String get devicesSubtitleReady;

  /// Title shown while connecting to a device
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get devicesTitleConnecting;

  /// Subtitle shown while connecting to a device
  ///
  /// In en, this message translates to:
  /// **'Opening the serial port…'**
  String get devicesSubtitleConnecting;

  /// Title shown when the connection failed
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get devicesTitleConnectFailed;

  /// Subtitle shown when the connection failed
  ///
  /// In en, this message translates to:
  /// **'Could not open the serial port. Try again.'**
  String get devicesSubtitleConnectFailed;

  /// Title shown when the device scan failed
  ///
  /// In en, this message translates to:
  /// **'Scan failed'**
  String get devicesTitleScanFailed;

  /// Subtitle shown when the device scan failed
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while listing devices.'**
  String get devicesSubtitleScanFailed;

  /// Fallback name for a device without a product name
  ///
  /// In en, this message translates to:
  /// **'Device without a name'**
  String get unknownDevice;

  /// Fallback manufacturer for a device without a manufacturer name
  ///
  /// In en, this message translates to:
  /// **'Unknown manufacturer'**
  String get unknownManufacturer;

  /// Connection state label when connected
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// Connection state label when disconnected
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get disconnected;

  /// Button label that opens the assistant sheet
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get assistant;

  /// Placeholder for the console command input
  ///
  /// In en, this message translates to:
  /// **'Type a command'**
  String get typeCommand;

  /// Tooltip for the send button
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// Hint shown in an empty console
  ///
  /// In en, this message translates to:
  /// **'Commands you send and the device output appear here.'**
  String get consoleEmptyHint;

  /// Button that returns to the devices screen after a connection loss
  ///
  /// In en, this message translates to:
  /// **'Back to devices'**
  String get backToDevices;

  /// Title of the assistant sheet
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get assistantTitle;

  /// Tooltip for the close button
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// Assistant mode tab that explains a topic
  ///
  /// In en, this message translates to:
  /// **'Explain'**
  String get modeExplain;

  /// Assistant mode tab that answers in at most two short sentences
  ///
  /// In en, this message translates to:
  /// **'Brief'**
  String get modeBrief;

  /// Assistant mode tab that returns only a command
  ///
  /// In en, this message translates to:
  /// **'Command only'**
  String get modeCommandOnly;

  /// Empty state of the assistant conversation
  ///
  /// In en, this message translates to:
  /// **'Ask about Marauder. The latest console lines are sent to Gemini along with your question.'**
  String get assistantEmpty;

  /// Shown while the assistant is generating a reply
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get assistantThinking;

  /// Button that copies a suggested command into the console input
  ///
  /// In en, this message translates to:
  /// **'Use command'**
  String get useCommand;

  /// Button that dismisses a dialog
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Title of the report dialog and tooltip of the report button
  ///
  /// In en, this message translates to:
  /// **'Report answer'**
  String get reportTitle;

  /// Explains what is sent with a report
  ///
  /// In en, this message translates to:
  /// **'The answer and the reason you pick are sent to the developer.'**
  String get reportHelper;

  /// Report reason for offensive content
  ///
  /// In en, this message translates to:
  /// **'Offensive or hateful'**
  String get reportReasonOffensive;

  /// Report reason for harmful content
  ///
  /// In en, this message translates to:
  /// **'Harmful or illegal'**
  String get reportReasonDangerous;

  /// Report reason for incorrect content
  ///
  /// In en, this message translates to:
  /// **'Wrong or misleading'**
  String get reportReasonIncorrect;

  /// Report reason for anything else
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reportReasonOther;

  /// Button that sends the report
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get reportSubmit;

  /// Shown under an answer after it was reported
  ///
  /// In en, this message translates to:
  /// **'Answer reported.'**
  String get reportSent;

  /// Placeholder for the assistant question input
  ///
  /// In en, this message translates to:
  /// **'Ask a question'**
  String get assistantFieldHint;

  /// Shown when the assistant has no API key
  ///
  /// In en, this message translates to:
  /// **'To use the assistant, add your Gemini API key.'**
  String get assistantNeedsApiKey;

  /// Button that opens the settings screen
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// Title of the settings screen
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Label of the API key field
  ///
  /// In en, this message translates to:
  /// **'Gemini API key'**
  String get apiKeyLabel;

  /// Helper text under the API key field
  ///
  /// In en, this message translates to:
  /// **'Only needed for the assistant. Stored on this device.'**
  String get apiKeyHelper;

  /// Placeholder of the API key field
  ///
  /// In en, this message translates to:
  /// **'Paste your key here'**
  String get apiKeyHint;

  /// Button that saves the API key
  ///
  /// In en, this message translates to:
  /// **'Save key'**
  String get save;

  /// Button that removes the saved API key
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// Tooltip that reveals the API key
  ///
  /// In en, this message translates to:
  /// **'Show API key'**
  String get showApiKey;

  /// Tooltip that hides the API key
  ///
  /// In en, this message translates to:
  /// **'Hide API key'**
  String get hideApiKey;

  /// Confirmation shown after saving the API key
  ///
  /// In en, this message translates to:
  /// **'API key saved.'**
  String get apiKeySaved;

  /// Confirmation shown after removing the API key
  ///
  /// In en, this message translates to:
  /// **'API key removed.'**
  String get apiKeyRemoved;

  /// Label of the language section
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// Language option that follows the device language
  ///
  /// In en, this message translates to:
  /// **'Use device language'**
  String get languageSystem;

  /// Language option for Brazilian Portuguese
  ///
  /// In en, this message translates to:
  /// **'Português (Brasil)'**
  String get languagePortuguese;

  /// Language option for English
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Label of the about section
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutLabel;

  /// Short description of the application
  ///
  /// In en, this message translates to:
  /// **'Open-source tool for mobile pentesting with ESP32 and firmwares like Marauder, created by researchers at CERISE-UFG.'**
  String get aboutText;

  /// Label of the responsible use section
  ///
  /// In en, this message translates to:
  /// **'Responsible use'**
  String get responsibleUseLabel;

  /// Responsible use notice
  ///
  /// In en, this message translates to:
  /// **'Use this tool only on networks and devices you own or have explicit permission to test.'**
  String get responsibleUseText;

  /// Error text for a serial open failure
  ///
  /// In en, this message translates to:
  /// **'Could not open the serial port.'**
  String get failureSerialOpen;

  /// Error text for a serial write failure
  ///
  /// In en, this message translates to:
  /// **'Could not send the command.'**
  String get failureSerialWrite;

  /// Error text when the serial connection is lost
  ///
  /// In en, this message translates to:
  /// **'Connection to the device was lost.'**
  String get failureConnectionLost;

  /// Error text when the API key is missing
  ///
  /// In en, this message translates to:
  /// **'The Gemini API key is not configured yet.'**
  String get failureMissingApiKey;

  /// Error text when the API key is invalid
  ///
  /// In en, this message translates to:
  /// **'The Gemini API key is invalid or expired.'**
  String get failureInvalidApiKey;

  /// Error text for a network failure
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your network and try again.'**
  String get failureNetwork;

  /// Error text for an assistant API failure
  ///
  /// In en, this message translates to:
  /// **'Gemini API error: {message}'**
  String failureAssistantApi(String message);

  /// Error text when a report could not be sent
  ///
  /// In en, this message translates to:
  /// **'Could not send the report. Try again later.'**
  String get failureReport;

  /// Error text for an unexpected failure
  ///
  /// In en, this message translates to:
  /// **'Unexpected error: {message}'**
  String failureUnexpected(String message);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
