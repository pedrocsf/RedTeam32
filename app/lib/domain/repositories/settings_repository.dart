abstract interface class SettingsRepository {
  Future<String?> loadApiKey();

  Future<void> saveApiKey(String apiKey);

  Future<void> removeApiKey();

  Future<String?> loadLanguage();

  Future<void> saveLanguage(String languageCode);
}
