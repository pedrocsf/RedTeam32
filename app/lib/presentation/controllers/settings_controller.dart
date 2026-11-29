import 'package:app/domain/entities/language_preference.dart';
import 'package:app/domain/usecases/load_api_key.dart';
import 'package:app/domain/usecases/load_language_preference.dart';
import 'package:app/domain/usecases/remove_api_key.dart';
import 'package:app/domain/usecases/save_api_key.dart';
import 'package:app/domain/usecases/save_language_preference.dart';
import 'package:flutter/widgets.dart';

class SettingsController extends ChangeNotifier {
  final LoadApiKey _loadApiKey;
  final SaveApiKey _saveApiKey;
  final RemoveApiKey _removeApiKey;
  final LoadLanguagePreference _loadLanguagePreference;
  final SaveLanguagePreference _saveLanguagePreference;

  String? _apiKey;
  LanguagePreference _language = LanguagePreference.system;
  bool _disposed = false;

  SettingsController({
    required LoadApiKey loadApiKey,
    required SaveApiKey saveApiKey,
    required RemoveApiKey removeApiKey,
    required LoadLanguagePreference loadLanguagePreference,
    required SaveLanguagePreference saveLanguagePreference,
  })  : _loadApiKey = loadApiKey,
        _saveApiKey = saveApiKey,
        _removeApiKey = removeApiKey,
        _loadLanguagePreference = loadLanguagePreference,
        _saveLanguagePreference = saveLanguagePreference;

  bool get hasApiKey => _apiKey != null && _apiKey!.trim().isNotEmpty;

  String? get apiKey => _apiKey;

  LanguagePreference get language => _language;

  Locale? get locale {
    switch (_language) {
      case LanguagePreference.system:
        return null;
      case LanguagePreference.portuguese:
        return const Locale('pt');
      case LanguagePreference.english:
        return const Locale('en');
    }
  }

  Future<void> load() async {
    _apiKey = await _loadApiKey();
    _language = await _loadLanguagePreference();
    notifyListeners();
  }

  Future<void> saveApiKey(String apiKey) async {
    final trimmed = apiKey.trim();
    if (trimmed.isEmpty) {
      return;
    }
    await _saveApiKey(trimmed);
    _apiKey = trimmed;
    notifyListeners();
  }

  Future<void> removeApiKey() async {
    await _removeApiKey();
    _apiKey = null;
    notifyListeners();
  }

  Future<void> saveLanguage(LanguagePreference preference) async {
    if (_language == preference) {
      return;
    }
    await _saveLanguagePreference(preference);
    _language = preference;
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (_disposed) {
      return;
    }
    super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
