import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_settings.dart';
import 'dart:convert';

class SettingsRepository {
  static const String _settingsKey = 'app_settings';

  Future<AppSettings> getSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final settingsString = prefs.getString(_settingsKey);

    if (settingsString != null) {
      final settingsMap = json.decode(settingsString) as Map<String, dynamic>;
      return AppSettings.fromMap(settingsMap);
    }

    return AppSettings(); // Return default settings
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    final settingsString = json.encode(settings.toMap());
    await prefs.setString(_settingsKey, settingsString);
  }
}
