import 'package:app/domain/entities/language_preference.dart';
import 'package:app/domain/repositories/settings_repository.dart';

class LoadLanguagePreference {
  final SettingsRepository _repository;

  const LoadLanguagePreference(this._repository);

  Future<LanguagePreference> call() async {
    final code = await _repository.loadLanguage();
    return LanguagePreference.values.firstWhere(
      (preference) => preference.name == code,
      orElse: () => LanguagePreference.system,
    );
  }
}
