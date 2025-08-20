import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fci_app_new/data/models/settings.dart';
import 'package:fci_app_new/data/providers/settings_provider.dart';
import 'package:fci_app_new/domain/repository/settings_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Language Settings Tests', () {
    late SettingsProvider settingsProvider;
    late SharedPreferences mockPrefs;

    setUp(() async {
      // Initialize SharedPreferences for testing
      SharedPreferences.setMockInitialValues({});
      mockPrefs = await SharedPreferences.getInstance();

      final repository = SettingsRepositoryImpl(prefs: mockPrefs);
      settingsProvider = SettingsProvider(repository: repository);
      await settingsProvider.loadSettings();
    });

    test('should have default Arabic locale', () async {
      expect(settingsProvider.settings?.locale.languageCode, equals('ar'));
      expect(settingsProvider.settings?.locale.countryCode, equals('SA'));
    });

    test('should change language to English', () async {
      const englishLocale = Locale('en', 'US');

      await settingsProvider.changeLanguage(englishLocale);

      expect(settingsProvider.settings?.locale.languageCode, equals('en'));
      expect(settingsProvider.settings?.locale.countryCode, equals('US'));
    });

    test('should change language to Arabic', () async {
      // First change to English
      await settingsProvider.changeLanguage(const Locale('en', 'US'));

      // Then change back to Arabic
      const arabicLocale = Locale('ar', 'SA');
      await settingsProvider.changeLanguage(arabicLocale);

      expect(settingsProvider.settings?.locale.languageCode, equals('ar'));
      expect(settingsProvider.settings?.locale.countryCode, equals('SA'));
    });

    test('should persist language changes', () async {
      const englishLocale = Locale('en', 'US');

      // Change language
      await settingsProvider.changeLanguage(englishLocale);

      // Create new provider instance to simulate app restart
      final newRepository = SettingsRepositoryImpl(prefs: mockPrefs);
      final newProvider = SettingsProvider(repository: newRepository);
      await newProvider.loadSettings();

      // Language should be persisted
      expect(newProvider.settings?.locale.languageCode, equals('en'));
      expect(newProvider.settings?.locale.countryCode, equals('US'));
    });

    test('should save language code to SharedPreferences', () async {
      const englishLocale = Locale('en', 'US');

      await settingsProvider.changeLanguage(englishLocale);

      expect(mockPrefs.getString('languageCode'), equals('en'));
      expect(mockPrefs.getString('countryCode'), equals('US'));
    });

    test('should load saved language from SharedPreferences', () async {
      // Manually set language in SharedPreferences
      await mockPrefs.setString('languageCode', 'en');
      await mockPrefs.setString('countryCode', 'US');

      // Create new provider instance
      final repository = SettingsRepositoryImpl(prefs: mockPrefs);
      final provider = SettingsProvider(repository: repository);
      await provider.loadSettings();

      expect(provider.settings?.locale.languageCode, equals('en'));
      expect(provider.settings?.locale.countryCode, equals('US'));
    });

    test('should handle missing country code gracefully', () async {
      // Set only language code
      await mockPrefs.setString('languageCode', 'en');
      // Remove country code if it exists
      await mockPrefs.remove('countryCode');

      final repository = SettingsRepositoryImpl(prefs: mockPrefs);
      final provider = SettingsProvider(repository: repository);
      await provider.loadSettings();

      expect(provider.settings?.locale.languageCode, equals('en'));
      // When country code is missing, it defaults to 'SA' in our implementation
      expect(provider.settings?.locale.countryCode, equals('SA'));
    });

    test('should notify listeners when language changes', () async {
      bool notified = false;

      settingsProvider.addListener(() {
        notified = true;
      });

      await settingsProvider.changeLanguage(const Locale('en', 'US'));

      expect(notified, isTrue);
    });

    test('should maintain other settings when changing language', () async {
      // Set initial settings
      await settingsProvider.toggleDarkMode(true);
      await settingsProvider.toggleNotifications(false);

      final initialDarkMode = settingsProvider.settings?.isDarkMode;
      final initialNotifications =
          settingsProvider.settings?.areNotificationsEnabled;

      // Change language
      await settingsProvider.changeLanguage(const Locale('en', 'US'));

      // Other settings should remain unchanged
      expect(settingsProvider.settings?.isDarkMode, equals(initialDarkMode));
      expect(settingsProvider.settings?.areNotificationsEnabled,
          equals(initialNotifications));
      expect(settingsProvider.settings?.locale.languageCode, equals('en'));
    });

    test('should create Settings with all required fields', () {
      const settings = Settings(
        isDarkMode: false,
        areNotificationsEnabled: true,
        locale: Locale('ar', 'SA'),
      );

      expect(settings.isDarkMode, isFalse);
      expect(settings.areNotificationsEnabled, isTrue);
      expect(settings.locale.languageCode, equals('ar'));
      expect(settings.locale.countryCode, equals('SA'));
    });

    test('should copy Settings with new locale', () {
      const originalSettings = Settings(
        isDarkMode: true,
        areNotificationsEnabled: false,
        locale: Locale('ar', 'SA'),
      );

      final newSettings = originalSettings.copyWith(
        locale: const Locale('en', 'US'),
      );

      expect(newSettings.isDarkMode, equals(originalSettings.isDarkMode));
      expect(newSettings.areNotificationsEnabled,
          equals(originalSettings.areNotificationsEnabled));
      expect(newSettings.locale.languageCode, equals('en'));
      expect(newSettings.locale.countryCode, equals('US'));
    });
  });
}
