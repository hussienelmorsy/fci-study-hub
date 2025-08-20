import 'package:flutter_test/flutter_test.dart';
import 'package:fci_app_new/data/datasources/locale/locale.dart';

void main() {
  group('Comprehensive Translation Tests', () {
    late MyLocale locale;

    setUp(() {
      locale = MyLocale();
    });

    test('should have all common translations in both languages', () {
      final commonKeys = [
        'app_title',
        'loading',
        'error',
        'success',
        'cancel',
        'ok',
        'yes',
        'no',
        'save',
        'delete',
        'edit',
        'add',
        'search',
        'back',
        'next',
        'previous',
        'skip',
        'done',
        'retry',
        'refresh',
      ];

      for (String key in commonKeys) {
        expect(locale.keys['ar']![key], isNotNull, reason: 'Arabic translation missing for key: $key');
        expect(locale.keys['en']![key], isNotNull, reason: 'English translation missing for key: $key');
        expect(locale.keys['ar']![key], isNotEmpty, reason: 'Arabic translation empty for key: $key');
        expect(locale.keys['en']![key], isNotEmpty, reason: 'English translation empty for key: $key');
      }
    });

    test('should have all login screen translations', () {
      final loginKeys = [
        'login',
        'login_as_student',
        'login_as_teacher',
        'email_hint',
        'password_hint',
        'forgot_password',
        'fci_hub',
        'faculty_name',
        'university_description',
        'email_required',
        'email_invalid',
        'password_required',
        'password_min_length',
      ];

      for (String key in loginKeys) {
        expect(locale.keys['ar']![key], isNotNull, reason: 'Arabic login translation missing for key: $key');
        expect(locale.keys['en']![key], isNotNull, reason: 'English login translation missing for key: $key');
      }
    });

    test('should have all home screen translations', () {
      final homeKeys = [
        'departments',
        'first_year',
        'second_year',
        'third_year',
        'fourth_year',
        'attendance',
        'calendar',
        'notes',
        'chat',
        'news',
        'courses',
        'no_departments',
        'error_occurred',
      ];

      for (String key in homeKeys) {
        expect(locale.keys['ar']![key], isNotNull, reason: 'Arabic home translation missing for key: $key');
        expect(locale.keys['en']![key], isNotNull, reason: 'English home translation missing for key: $key');
      }
    });

    test('should have all navigation translations', () {
      final navKeys = [
        'home',
        'schedule',
        'profile',
        'more',
      ];

      for (String key in navKeys) {
        expect(locale.keys['ar']![key], isNotNull, reason: 'Arabic nav translation missing for key: $key');
        expect(locale.keys['en']![key], isNotNull, reason: 'English nav translation missing for key: $key');
      }
    });

    test('should have all settings screen translations', () {
      final settingsKeys = [
        'general_settings',
        'account',
        'dark_mode',
        'notifications',
        'language',
        'arabic',
        'english',
        'logout',
        'logout_confirmation',
      ];

      for (String key in settingsKeys) {
        expect(locale.keys['ar']![key], isNotNull, reason: 'Arabic settings translation missing for key: $key');
        expect(locale.keys['en']![key], isNotNull, reason: 'English settings translation missing for key: $key');
      }
    });

    test('should have all chat screen translations', () {
      final chatKeys = [
        'chats',
        'type_message',
        'send',
        'no_messages',
        'start_conversation',
        'select_user',
        'users',
        'new_chat',
      ];

      for (String key in chatKeys) {
        expect(locale.keys['ar']![key], isNotNull, reason: 'Arabic chat translation missing for key: $key');
        expect(locale.keys['en']![key], isNotNull, reason: 'English chat translation missing for key: $key');
      }
    });

    test('should have all course screen translations', () {
      final courseKeys = [
        'course_materials',
        'exams',
        'pdfs',
        'books',
        'videos',
        'no_courses',
        'search_courses',
        'search_hint',
        'no_results',
        'search_empty_state',
      ];

      for (String key in courseKeys) {
        expect(locale.keys['ar']![key], isNotNull, reason: 'Arabic course translation missing for key: $key');
        expect(locale.keys['en']![key], isNotNull, reason: 'English course translation missing for key: $key');
      }
    });

    test('should have all material viewer translations', () {
      final materialKeys = [
        'materials',
        'tests',
        'lecture_materials',
        'sections',
        'homework',
        'no_materials',
        'downloading',
        'download_success',
        'download_failed',
        'opening_file',
        'file_not_found',
        'search_materials',
        'search_by_title',
        'search_by_doctor',
        'search_by_description',
      ];

      for (String key in materialKeys) {
        expect(locale.keys['ar']![key], isNotNull, reason: 'Arabic material translation missing for key: $key');
        expect(locale.keys['en']![key], isNotNull, reason: 'English material translation missing for key: $key');
      }
    });

    test('should have all profile screen translations', () {
      final profileKeys = [
        'profile_page',
        'refresh_data',
        'error_fetching_data',
        'try_again',
        'no_data_available',
        'gender',
        'college',
        'university',
        'level',
        'specialization',
        'academic_degree',
        'student_id',
        'gpa',
        'male',
        'female',
      ];

      for (String key in profileKeys) {
        expect(locale.keys['ar']![key], isNotNull, reason: 'Arabic profile translation missing for key: $key');
        expect(locale.keys['en']![key], isNotNull, reason: 'English profile translation missing for key: $key');
      }
    });

    test('should have all onboarding screen translations', () {
      final onboardingKeys = [
        'welcome_to_fci',
        'integrated_platform',
        'browse_news',
        'check_schedule',
        'confirm_attendance',
        'get_started',
      ];

      for (String key in onboardingKeys) {
        expect(locale.keys['ar']![key], isNotNull, reason: 'Arabic onboarding translation missing for key: $key');
        expect(locale.keys['en']![key], isNotNull, reason: 'English onboarding translation missing for key: $key');
      }
    });

    test('should have all schedule screen translations', () {
      final scheduleKeys = [
        'lecture_schedule',
        'lectures',
        'upcoming',
        'next_lecture',
        'countdown',
        'no_lectures',
        'lecture_time',
        'lecture_hall',
        'instructor',
        'subject',
        'duration',
        'starts_in',
        'ended',
        'in_progress',
      ];

      for (String key in scheduleKeys) {
        expect(locale.keys['ar']![key], isNotNull, reason: 'Arabic schedule translation missing for key: $key');
        expect(locale.keys['en']![key], isNotNull, reason: 'English schedule translation missing for key: $key');
      }
    });

    test('should have all error message translations', () {
      final errorKeys = [
        'network_error',
        'server_error',
        'connection_timeout',
        'no_internet',
        'file_not_supported',
        'storage_permission_required',
        'unexpected_error',
        'try_again_later',
      ];

      for (String key in errorKeys) {
        expect(locale.keys['ar']![key], isNotNull, reason: 'Arabic error translation missing for key: $key');
        expect(locale.keys['en']![key], isNotNull, reason: 'English error translation missing for key: $key');
      }
    });

    test('should have all validation message translations', () {
      final validationKeys = [
        'field_required',
        'invalid_email',
        'password_too_short',
        'passwords_dont_match',
        'invalid_phone',
        'invalid_url',
        'file_too_large',
        'invalid_file_type',
      ];

      for (String key in validationKeys) {
        expect(locale.keys['ar']![key], isNotNull, reason: 'Arabic validation translation missing for key: $key');
        expect(locale.keys['en']![key], isNotNull, reason: 'English validation translation missing for key: $key');
      }
    });

    test('should not have duplicate keys in same language', () {
      final arabicKeys = locale.keys['ar']!.keys.toList();
      final englishKeys = locale.keys['en']!.keys.toList();
      
      final arabicDuplicates = arabicKeys.where((key) => arabicKeys.where((k) => k == key).length > 1).toSet();
      final englishDuplicates = englishKeys.where((key) => englishKeys.where((k) => k == key).length > 1).toSet();
      
      expect(arabicDuplicates, isEmpty, reason: 'Duplicate Arabic keys found: $arabicDuplicates');
      expect(englishDuplicates, isEmpty, reason: 'Duplicate English keys found: $englishDuplicates');
    });

    test('should have same keys in both languages', () {
      final arabicKeys = locale.keys['ar']!.keys.toSet();
      final englishKeys = locale.keys['en']!.keys.toSet();
      
      final missingInEnglish = arabicKeys.difference(englishKeys);
      final missingInArabic = englishKeys.difference(arabicKeys);
      
      expect(missingInEnglish, isEmpty, reason: 'Keys missing in English: $missingInEnglish');
      expect(missingInArabic, isEmpty, reason: 'Keys missing in Arabic: $missingInArabic');
    });

    test('should not have empty translations', () {
      locale.keys['ar']!.forEach((key, value) {
        expect(value.trim(), isNotEmpty, reason: 'Empty Arabic translation for key: $key');
      });
      
      locale.keys['en']!.forEach((key, value) {
        expect(value.trim(), isNotEmpty, reason: 'Empty English translation for key: $key');
      });
    });
  });
}
