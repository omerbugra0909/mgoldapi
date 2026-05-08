import 'package:shared_preferences/shared_preferences.dart';

class ApiSettingsStorage {
  static const _baseUrlKey = 'mgold_api_base_url';

  Future<String?> readBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_baseUrlKey)?.trim();
    if (raw == null || raw.isEmpty) {
      return null;
    }

    return raw;
  }

  Future<void> writeBaseUrl(String baseUrl) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_baseUrlKey, baseUrl.trim());
  }

  Future<void> clearBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_baseUrlKey);
  }
}
