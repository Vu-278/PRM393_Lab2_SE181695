import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const String _apiKeyPrefKey = 'openalex_api_key';

  static Future<String> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_apiKeyPrefKey) ?? '';
  }

  static Future<void> saveApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apiKeyPrefKey, key.trim());
  }
}
