import 'package:app/domain/repositories/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesSettingsRepository implements SettingsRepository {
  static const String _apiKeyPreference = 'gemini_api_key';
  static const String _languagePreference = 'language_preference';

  @override
  Future<String?> loadApiKey() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_apiKeyPreference);
  }

  @override
  Future<void> saveApiKey(String apiKey) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_apiKeyPreference, apiKey);
  }

  @override
  Future<void> removeApiKey() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_apiKeyPreference);
  }

  @override
  Future<String?> loadLanguage() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_languagePreference);
  }

  @override
  Future<void> saveLanguage(String languageCode) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_languagePreference, languageCode);
  }
}
