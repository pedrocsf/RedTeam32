import 'package:app/domain/repositories/settings_repository.dart';

class LoadApiKey {
  final SettingsRepository _repository;

  const LoadApiKey(this._repository);

  Future<String?> call() => _repository.loadApiKey();
}
