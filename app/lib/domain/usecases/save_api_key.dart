import 'package:app/domain/repositories/settings_repository.dart';

class SaveApiKey {
  final SettingsRepository _repository;

  const SaveApiKey(this._repository);

  Future<void> call(String apiKey) => _repository.saveApiKey(apiKey);
}
