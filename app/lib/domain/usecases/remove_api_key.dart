import 'package:app/domain/repositories/settings_repository.dart';

class RemoveApiKey {
  final SettingsRepository _repository;

  const RemoveApiKey(this._repository);

  Future<void> call() => _repository.removeApiKey();
}
