import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService extends ChangeNotifier {
  static const String _keyFavorites = 'classic_car_favorites';
  static const String _keyProfileName = 'profile_user_name';
  static const String _keyProfileEmail = 'profile_user_email';
  static const String _keyThemeMode = 'app_theme_mode'; // 'light' or 'dark'
  static const String _keyLanguage = 'app_language_code'; // 'id' or 'en'

  final SharedPreferences? _prefs;

  Set<String> _favoriteIds = {};
  String _profileName = 'Kolektor Klasik';
  String _profileEmail = '';
  ThemeMode _themeMode = ThemeMode.light;
  Locale _locale = const Locale('id');

  LocalStorageService(this._prefs) {
    _loadFromPrefs();
  }

  static Future<LocalStorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStorageService(prefs);
  }

  void _loadFromPrefs() {
    final prefs = _prefs;
    if (prefs == null) return;

    try {
      final favList = prefs.getStringList(_keyFavorites);
      if (favList != null) {
        _favoriteIds = favList
            .where((id) => id.trim().isNotEmpty)
            .toSet();
      }

      final savedName = prefs.getString(_keyProfileName);
      if (savedName != null && savedName.trim().isNotEmpty) {
        _profileName = savedName.trim();
      }

      _profileEmail = prefs.getString(_keyProfileEmail) ?? '';

      final themeStr = prefs.getString(_keyThemeMode);
      if (themeStr == 'dark') {
        _themeMode = ThemeMode.dark;
      } else {
        _themeMode = ThemeMode.light;
      }

      final langStr = prefs.getString(_keyLanguage);
      if (langStr == 'en') {
        _locale = const Locale('en');
      } else {
        _locale = const Locale('id');
      }
    } catch (_) {
      // In case prefs data is corrupted, fall back safely to defaults
      _favoriteIds = {};
      _profileName = 'Kolektor Klasik';
      _profileEmail = '';
      _themeMode = ThemeMode.light;
      _locale = const Locale('id');
    }
  }

  // --- Favorites ---
  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);

  bool isFavorite(String carId) => _favoriteIds.contains(carId);

  Future<void> toggleFavorite(String carId) async {
    final id = carId.trim();
    if (id.isEmpty) return;

    if (_favoriteIds.contains(id)) {
      _favoriteIds.remove(id);
    } else {
      _favoriteIds.add(id);
    }
    notifyListeners();
    final prefs = _prefs;
    if (prefs != null) {
      try {
        await prefs.setStringList(_keyFavorites, _favoriteIds.toList());
      } catch (_) {
        // Disk persistence error handled gracefully
      }
    }
  }

  Future<void> removeFavorite(String carId) async {
    final id = carId.trim();
    if (id.isEmpty) return;

    if (_favoriteIds.remove(id)) {
      notifyListeners();
      final prefs = _prefs;
      if (prefs != null) {
        try {
          await prefs.setStringList(_keyFavorites, _favoriteIds.toList());
        } catch (_) {
          // Disk persistence error handled gracefully
        }
      }
    }
  }

  // --- Profile ---
  String get profileName => _profileName;
  String get profileEmail => _profileEmail;

  Future<void> updateProfile({required String name, String email = ''}) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError('Nama tidak boleh kosong');
    }
    _profileName = trimmedName;
    _profileEmail = email.trim();
    notifyListeners();

    final prefs = _prefs;
    if (prefs != null) {
      try {
        await prefs.setString(_keyProfileName, _profileName);
        await prefs.setString(_keyProfileEmail, _profileEmail);
      } catch (_) {
        // Disk persistence error handled gracefully
      }
    }
  }

  // --- Theme ---
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();

    final prefs = _prefs;
    if (prefs != null) {
      try {
        await prefs.setString(
          _keyThemeMode,
          mode == ThemeMode.dark ? 'dark' : 'light',
        );
      } catch (_) {
        // Disk persistence error handled gracefully
      }
    }
  }

  // --- Language ---
  Locale get locale => _locale;
  bool get isIndonesian => _locale.languageCode == 'id';

  Future<void> setLocale(Locale loc) async {
    if (_locale.languageCode == loc.languageCode) return;
    _locale = loc;
    notifyListeners();

    final prefs = _prefs;
    if (prefs != null) {
      try {
        await prefs.setString(_keyLanguage, loc.languageCode);
      } catch (_) {
        // Disk persistence error handled gracefully
      }
    }
  }
}
