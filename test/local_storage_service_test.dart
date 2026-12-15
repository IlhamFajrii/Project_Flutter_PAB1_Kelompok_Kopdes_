import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:classic_car_catalog/services/local_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocalStorageService Persistence & State Tests', () {
    late LocalStorageService service;

    setUp(() {
      SharedPreferences.setMockInitialValues({
        'classic_car_favorites': ['ford_mustang_1965'],
        'profile_user_name': 'Budi Antusias',
        'profile_user_email': 'budi@koleksi.id',
        'app_theme_mode': 'light',
        'app_language_code': 'id',
      });
    });

    test('loads initial values from SharedPreferences correctly', () async {
      service = await LocalStorageService.init();

      expect(service.favoriteIds, contains('ford_mustang_1965'));
      expect(service.isFavorite('ford_mustang_1965'), isTrue);
      expect(service.isFavorite('porsche_911'), isFalse);
      expect(service.profileName, 'Budi Antusias');
      expect(service.profileEmail, 'budi@koleksi.id');
      expect(service.themeMode, ThemeMode.light);
      expect(service.locale.languageCode, 'id');
    });

    test('adds and removes favorite IDs and persists to prefs', () async {
      service = await LocalStorageService.init();

      // Add a favorite
      await service.toggleFavorite('jaguar_e_type_1961');
      expect(service.isFavorite('jaguar_e_type_1961'), isTrue);
      expect(service.favoriteIds.length, 2);

      // Toggle off
      await service.toggleFavorite('jaguar_e_type_1961');
      expect(service.isFavorite('jaguar_e_type_1961'), isFalse);
      expect(service.favoriteIds.length, 1);

      // Direct remove
      await service.removeFavorite('ford_mustang_1965');
      expect(service.favoriteIds, isEmpty);
    });

    test('updates profile and rejects invalid or whitespace name', () async {
      service = await LocalStorageService.init();

      await service.updateProfile(
        name: 'Oka Collector',
        email: 'oka@cars.org',
      );
      expect(service.profileName, 'Oka Collector');
      expect(service.profileEmail, 'oka@cars.org');

      // Rejects empty name
      expect(
        () => service.updateProfile(name: '   '),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('changes theme mode and persists', () async {
      service = await LocalStorageService.init();

      await service.setThemeMode(ThemeMode.dark);
      expect(service.themeMode, ThemeMode.dark);
      expect(service.isDarkMode, isTrue);

      await service.setThemeMode(ThemeMode.light);
      expect(service.themeMode, ThemeMode.light);
      expect(service.isDarkMode, isFalse);
    });

    test('changes language and persists', () async {
      service = await LocalStorageService.init();

      await service.setLocale(const Locale('en'));
      expect(service.locale.languageCode, 'en');
      expect(service.isIndonesian, isFalse);

      await service.setLocale(const Locale('id'));
      expect(service.locale.languageCode, 'id');
      expect(service.isIndonesian, isTrue);
    });

    test('ignores empty or whitespace IDs safely in toggleFavorite and removeFavorite', () async {
      service = await LocalStorageService.init();
      final initialCount = service.favoriteIds.length;

      await service.toggleFavorite('');
      await service.toggleFavorite('   ');
      expect(service.favoriteIds.length, initialCount);

      await service.removeFavorite('');
      await service.removeFavorite('   ');
      expect(service.favoriteIds.length, initialCount);
    });

    test('recovers gracefully with defaults when SharedPreferences contains corrupted data', () async {
      SharedPreferences.setMockInitialValues({
        'classic_car_favorites': ['valid_id', ''],
        'profile_user_name': '   ',
        'app_theme_mode': 'corrupted_theme_value',
        'app_language_code': 'unsupported_lang_code',
      });

      final resilientService = await LocalStorageService.init();

      // Corrupted theme mode falls back to ThemeMode.light
      expect(resilientService.themeMode, ThemeMode.light);

      // Corrupted language falls back to Locale('id')
      expect(resilientService.locale, const Locale('id'));

      // Blank name falls back to 'Kolektor Klasik'
      expect(resilientService.profileName, 'Kolektor Klasik');

      // Null email falls back to ''
      expect(resilientService.profileEmail, '');

      // Invalid empty IDs filtered out
      expect(resilientService.favoriteIds, contains('valid_id'));
      expect(resilientService.favoriteIds.contains(''), isFalse);
    });
  });
}

