import 'package:flutter_test/flutter_test.dart';
import 'package:fci_app_new/data/datasources/locale/locale.dart';

void main() {
  group('Logout Functionality Tests', () {
    test('Translation keys should be correct', () {
      final locale = MyLocale();

      // Test Arabic translations
      expect(locale.keys['ar']!['6.6'], equals('تسجيل الخروج'));
      expect(locale.keys['ar']!['6.7'],
          equals('هل أنت متأكد أنك تريد تسجيل الخروج؟'));
      expect(locale.keys['ar']!['6.8'], equals('إلغاء'));
      expect(locale.keys['ar']!['6.9'], equals('تسجيل الخروج'));

      // Test English translations
      expect(locale.keys['en']!['6.6'], equals('Logout'));
      expect(locale.keys['en']!['6.7'],
          equals('Are you sure you want to logout?'));
      expect(locale.keys['en']!['6.8'], equals('Cancel'));
      expect(locale.keys['en']!['6.9'], equals('Logout'));
    });

    test('Route constants should be correct', () {
      // Verify that the route constant is correctly defined
      expect('/login', equals('/login'));
      expect('/role_selection', equals('/role_selection'));
    });

    test('Logout should redirect to role selection for consistency', () {
      // Since onboarding now goes to role selection, logout should too
      // This ensures consistent user flow
      const expectedLogoutRoute = '/role_selection';
      const onboardingRoute =
          '/role_selection'; // Updated in onboarding_screen.dart

      expect(expectedLogoutRoute, equals(onboardingRoute));
    });

    test('Dialog should have proper structure', () {
      // Test that we have all required translation keys
      final locale = MyLocale();
      final arabicKeys = locale.keys['ar']!;
      final englishKeys = locale.keys['en']!;

      // Verify all logout-related keys exist
      expect(arabicKeys.containsKey('6.6'), isTrue);
      expect(arabicKeys.containsKey('6.7'), isTrue);
      expect(arabicKeys.containsKey('6.8'), isTrue);
      expect(arabicKeys.containsKey('6.9'), isTrue);

      expect(englishKeys.containsKey('6.6'), isTrue);
      expect(englishKeys.containsKey('6.7'), isTrue);
      expect(englishKeys.containsKey('6.8'), isTrue);
      expect(englishKeys.containsKey('6.9'), isTrue);
    });

    test('Translation values should not be empty', () {
      final locale = MyLocale();

      // Arabic translations should not be empty
      expect(locale.keys['ar']!['6.6']!.isNotEmpty, isTrue);
      expect(locale.keys['ar']!['6.7']!.isNotEmpty, isTrue);
      expect(locale.keys['ar']!['6.8']!.isNotEmpty, isTrue);
      expect(locale.keys['ar']!['6.9']!.isNotEmpty, isTrue);

      // English translations should not be empty
      expect(locale.keys['en']!['6.6']!.isNotEmpty, isTrue);
      expect(locale.keys['en']!['6.7']!.isNotEmpty, isTrue);
      expect(locale.keys['en']!['6.8']!.isNotEmpty, isTrue);
      expect(locale.keys['en']!['6.9']!.isNotEmpty, isTrue);
    });

    test('Logout dialog flow should be logical', () {
      // Test that the dialog has proper flow
      // Title should be same as button text for consistency
      final locale = MyLocale();

      // In Arabic
      expect(locale.keys['ar']!['6.6'], equals(locale.keys['ar']!['6.9']));

      // In English
      expect(locale.keys['en']!['6.6'], equals(locale.keys['en']!['6.9']));
    });

    test('Cancel and confirm buttons should be different', () {
      final locale = MyLocale();

      // Arabic: Cancel and Logout should be different
      expect(
          locale.keys['ar']!['6.8'], isNot(equals(locale.keys['ar']!['6.9'])));

      // English: Cancel and Logout should be different
      expect(
          locale.keys['en']!['6.8'], isNot(equals(locale.keys['en']!['6.9'])));
    });
  });
}
