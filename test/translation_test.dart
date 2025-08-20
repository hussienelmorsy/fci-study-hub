import 'package:flutter_test/flutter_test.dart';
import 'package:fci_app_new/data/datasources/locale/locale.dart';

void main() {
  group('Translation Tests', () {
    test('should have FciHub as title translation', () {
      final locale = MyLocale();
      
      // Test Arabic translation
      expect(locale.keys['ar']!['1.7'], equals('FciHub'));
      
      // Test English translation
      expect(locale.keys['en']!['1.7'], equals('FciHub'));
    });

    test('should have correct subtitle translations', () {
      final locale = MyLocale();
      
      // Test Arabic translations
      expect(locale.keys['ar']!['1.8'], equals('كلية الحاسبات والمعلومات'));
      expect(locale.keys['ar']!['1.9'], equals('كلية حكومية مصرية'));
      
      // Test English translations
      expect(locale.keys['en']!['1.8'], equals('Faculty of Computers and Information'));
      expect(locale.keys['en']!['1.9'], equals('An Egyptian public university'));
    });
  });
}
