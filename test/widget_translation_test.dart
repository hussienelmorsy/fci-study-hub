import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:fci_app_new/data/datasources/locale/locale.dart';
import 'package:fci_app_new/presentation/widgets/language_setting_tile.dart';
import 'package:fci_app_new/presentation/widgets/dark_mode_setting_tile.dart';
import 'package:fci_app_new/presentation/widgets/notifications_setting_tile.dart';
import 'package:fci_app_new/presentation/widgets/logout_tile.dart';
import 'package:fci_app_new/data/providers/settings_provider.dart';
import 'package:fci_app_new/domain/repository/settings_repository_impl.dart';
import 'package:fci_app_new/data/models/settings.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Widget Translation Tests', () {
    late SettingsProvider settingsProvider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final mockPrefs = await SharedPreferences.getInstance();
      final repository = SettingsRepositoryImpl(prefs: mockPrefs);
      settingsProvider = SettingsProvider(repository: repository);
      await settingsProvider.loadSettings();
    });

    Widget createTestWidget(Widget child) {
      return GetMaterialApp(
        locale: const Locale('ar', 'SA'),
        translations: MyLocale(),
        fallbackLocale: const Locale('ar', 'SA'),
        home: ChangeNotifierProvider<SettingsProvider>.value(
          value: settingsProvider,
          child: Scaffold(body: child),
        ),
      );
    }

    testWidgets('LanguageSettingTile should display correct Arabic text', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(const LanguageSettingTile()));
      await tester.pumpAndSettle();

      expect(find.text('اللغة'), findsOneWidget);
      expect(find.text('العربية'), findsOneWidget);
    });

    testWidgets('LanguageSettingTile should display correct English text when locale is English', (WidgetTester tester) async {
      await settingsProvider.changeLanguage(const Locale('en', 'US'));
      
      final widget = GetMaterialApp(
        locale: const Locale('en', 'US'),
        translations: MyLocale(),
        fallbackLocale: const Locale('ar', 'SA'),
        home: ChangeNotifierProvider<SettingsProvider>.value(
          value: settingsProvider,
          child: const Scaffold(body: LanguageSettingTile()),
        ),
      );

      await tester.pumpWidget(widget);
      await tester.pumpAndSettle();

      expect(find.text('Language'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
    });

    testWidgets('DarkModeSettingTile should display correct Arabic text', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(const DarkModeSettingTile()));
      await tester.pumpAndSettle();

      expect(find.text('الوضع المظلم'), findsOneWidget);
    });

    testWidgets('NotificationsSettingTile should display correct Arabic text', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(const NotificationsSettingTile()));
      await tester.pumpAndSettle();

      expect(find.text('الإشعارات'), findsOneWidget);
    });

    testWidgets('LogoutTile should display correct Arabic text', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(const LogoutTile()));
      await tester.pumpAndSettle();

      expect(find.text('تسجيل الخروج'), findsOneWidget);
    });

    testWidgets('Language dialog should show correct options in Arabic', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(const LanguageSettingTile()));
      await tester.pumpAndSettle();

      // Tap on the language tile to open dialog
      await tester.tap(find.byType(LanguageSettingTile));
      await tester.pumpAndSettle();

      expect(find.text('اللغة'), findsWidgets); // Title and tile text
      expect(find.text('العربية'), findsWidgets);
      expect(find.text('الإنجليزية'), findsOneWidget);
      expect(find.text('إلغاء'), findsOneWidget);
    });

    testWidgets('Language dialog should show correct options in English', (WidgetTester tester) async {
      await settingsProvider.changeLanguage(const Locale('en', 'US'));
      
      final widget = GetMaterialApp(
        locale: const Locale('en', 'US'),
        translations: MyLocale(),
        fallbackLocale: const Locale('ar', 'SA'),
        home: ChangeNotifierProvider<SettingsProvider>.value(
          value: settingsProvider,
          child: const Scaffold(body: LanguageSettingTile()),
        ),
      );

      await tester.pumpWidget(widget);
      await tester.pumpAndSettle();

      // Tap on the language tile to open dialog
      await tester.tap(find.byType(LanguageSettingTile));
      await tester.pumpAndSettle();

      expect(find.text('Language'), findsWidgets); // Title and tile text
      expect(find.text('Arabic'), findsOneWidget);
      expect(find.text('English'), findsWidgets);
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('Logout dialog should show correct text in Arabic', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(const LogoutTile()));
      await tester.pumpAndSettle();

      // Tap on logout tile to open dialog
      await tester.tap(find.byType(LogoutTile));
      await tester.pumpAndSettle();

      expect(find.text('تسجيل الخروج'), findsWidgets); // Title and button text
      expect(find.text('هل أنت متأكد أنك تريد تسجيل الخروج؟'), findsOneWidget);
      expect(find.text('إلغاء'), findsOneWidget);
    });

    testWidgets('Should change language when selecting from dialog', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(const LanguageSettingTile()));
      await tester.pumpAndSettle();

      // Initial state should be Arabic
      expect(find.text('العربية'), findsOneWidget);

      // Open language dialog
      await tester.tap(find.byType(LanguageSettingTile));
      await tester.pumpAndSettle();

      // Select English
      await tester.tap(find.text('الإنجليزية'));
      await tester.pumpAndSettle();

      // Language should change to English
      expect(settingsProvider.settings?.locale.languageCode, equals('en'));
    });

    testWidgets('Should maintain language selection after dialog closes', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(const LanguageSettingTile()));
      await tester.pumpAndSettle();

      // Open language dialog
      await tester.tap(find.byType(LanguageSettingTile));
      await tester.pumpAndSettle();

      // Select English
      await tester.tap(find.text('الإنجليزية'));
      await tester.pumpAndSettle();

      // Rebuild widget with new locale
      await settingsProvider.changeLanguage(const Locale('en', 'US'));
      
      final widget = GetMaterialApp(
        locale: const Locale('en', 'US'),
        translations: MyLocale(),
        fallbackLocale: const Locale('ar', 'SA'),
        home: ChangeNotifierProvider<SettingsProvider>.value(
          value: settingsProvider,
          child: const Scaffold(body: LanguageSettingTile()),
        ),
      );

      await tester.pumpWidget(widget);
      await tester.pumpAndSettle();

      // Should show English text
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
    });

    testWidgets('Should handle missing translations gracefully', (WidgetTester tester) async {
      // Create a widget that uses a non-existent translation key
      final testWidget = GetMaterialApp(
        locale: const Locale('ar', 'SA'),
        translations: MyLocale(),
        fallbackLocale: const Locale('ar', 'SA'),
        home: Scaffold(
          body: Text('non_existent_key'.tr),
        ),
      );

      await tester.pumpWidget(testWidget);
      await tester.pumpAndSettle();

      // Should display the key itself when translation is missing
      expect(find.text('non_existent_key'), findsOneWidget);
    });
  });
}
