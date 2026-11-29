import 'package:app/domain/entities/language_preference.dart';
import 'package:app/domain/repositories/settings_repository.dart';

class SaveLanguagePreference {
  final SettingsRepository _repository;

  const SaveLanguagePreference(this._repository);

  Future<void> call(LanguagePreference preference) =>
      _repository.saveLanguage(preference.name);
}
