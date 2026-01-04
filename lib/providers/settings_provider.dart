import 'package:flutter/foundation.dart';
import '../models/app_settings.dart';
import '../repositories/settings_repository.dart';

class SettingsProvider with ChangeNotifier {
  final SettingsRepository _repository;
  AppSettings _settings = AppSettings();
  bool _isLoading = false;

  AppSettings get settings => _settings;
  bool get isLoading => _isLoading;

  SettingsProvider({required SettingsRepository repository})
    : _repository = repository;

  Future<void> loadSettings() async {
    _isLoading = true;
    notifyListeners();

    try {
      _settings = await _repository.getSettings();
    } catch (e) {
      debugPrint('Error loading settings: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveSettings(AppSettings newSettings) async {
    try {
      await _repository.saveSettings(newSettings);
      _settings = newSettings;
      notifyListeners();
    } catch (e) {
      debugPrint('Error saving settings: $e');
    }
  }

  Future<void> updateMaxWishesOnHome(int value) async {
    final newSettings = _settings.copyWith(maxWishesOnHome: value);
    await saveSettings(newSettings);
  }

  Future<void> updateMaxHighIntensityWishes(int value) async {
    final newSettings = _settings.copyWith(maxHighIntensityWishes: value);
    await saveSettings(newSettings);
  }

  Future<void> toggleThemeMode() async {
    final newSettings = _settings.copyWith(isDarkMode: !_settings.isDarkMode);
    await saveSettings(newSettings);
  }
}
