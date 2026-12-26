import 'package:app/data/repositories/email_report_repository.dart';
import 'package:app/data/repositories/gemini_assistant_repository.dart';
import 'package:app/data/repositories/shared_preferences_settings_repository.dart';
import 'package:app/data/repositories/usb_serial_repository.dart';
import 'package:app/domain/entities/serial_device.dart';
import 'package:app/domain/repositories/assistant_repository.dart';
import 'package:app/domain/repositories/report_repository.dart';
import 'package:app/domain/repositories/serial_repository.dart';
import 'package:app/domain/repositories/settings_repository.dart';
import 'package:app/domain/usecases/ask_assistant.dart';
import 'package:app/domain/usecases/connect_serial_device.dart';
import 'package:app/domain/usecases/disconnect_serial_device.dart';
import 'package:app/domain/usecases/list_serial_devices.dart';
import 'package:app/domain/usecases/load_api_key.dart';
import 'package:app/domain/usecases/load_language_preference.dart';
import 'package:app/domain/usecases/remove_api_key.dart';
import 'package:app/domain/usecases/report_answer.dart';
import 'package:app/domain/usecases/reset_assistant_conversation.dart';
import 'package:app/domain/usecases/save_api_key.dart';
import 'package:app/domain/usecases/save_language_preference.dart';
import 'package:app/domain/usecases/send_serial_command.dart';
import 'package:app/domain/usecases/watch_serial_lines.dart';
import 'package:app/presentation/controllers/assistant_controller.dart';
import 'package:app/presentation/controllers/console_controller.dart';
import 'package:app/presentation/controllers/devices_controller.dart';
import 'package:app/presentation/controllers/settings_controller.dart';

class AppDependencies {
  final SerialRepository serialRepository;
  final AssistantRepository assistantRepository;
  final SettingsRepository settingsRepository;
  final ReportRepository reportRepository;

  late final SettingsController settingsController = SettingsController(
    loadApiKey: LoadApiKey(settingsRepository),
    saveApiKey: SaveApiKey(settingsRepository),
    removeApiKey: RemoveApiKey(settingsRepository),
    loadLanguagePreference: LoadLanguagePreference(settingsRepository),
    saveLanguagePreference: SaveLanguagePreference(settingsRepository),
  );

  AppDependencies({
    required this.serialRepository,
    required this.assistantRepository,
    required this.settingsRepository,
    required this.reportRepository,
  });

  factory AppDependencies.production() {
    return AppDependencies(
      serialRepository: UsbSerialRepository(),
      assistantRepository: GeminiAssistantRepository(),
      settingsRepository: SharedPreferencesSettingsRepository(),
      reportRepository: EmailReportRepository(),
    );
  }

  DevicesController createDevicesController() {
    return DevicesController(
      listSerialDevices: ListSerialDevices(serialRepository),
      connectSerialDevice: ConnectSerialDevice(serialRepository),
    );
  }

  ConsoleController createConsoleController(SerialDevice device) {
    return ConsoleController(
      sendSerialCommand: SendSerialCommand(serialRepository),
      disconnectSerialDevice: DisconnectSerialDevice(serialRepository),
      watchSerialLines: WatchSerialLines(serialRepository),
    );
  }

  AssistantController createAssistantController() {
    return AssistantController(
      askAssistant: AskAssistant(assistantRepository, settingsRepository),
      resetAssistantConversation:
          ResetAssistantConversation(assistantRepository),
      reportAnswer: ReportAnswer(reportRepository),
    );
  }
}
