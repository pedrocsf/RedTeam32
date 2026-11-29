import 'package:app/domain/entities/app_failure.dart';
import 'package:app/domain/entities/assistant_question.dart';
import 'package:app/domain/repositories/assistant_repository.dart';
import 'package:app/domain/repositories/settings_repository.dart';

class AskAssistant {
  final AssistantRepository _assistantRepository;
  final SettingsRepository _settingsRepository;

  const AskAssistant(this._assistantRepository, this._settingsRepository);

  Future<String> call(AssistantQuestion question) async {
    final apiKey = await _settingsRepository.loadApiKey();
    if (apiKey == null || apiKey.trim().isEmpty) {
      throw const MissingApiKeyFailure();
    }
    return _assistantRepository.ask(question, apiKey: apiKey);
  }
}
