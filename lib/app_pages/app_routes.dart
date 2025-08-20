// lib/app_pages/app_routes.dart

/// This class defines the routes used in the application.
abstract class AppRoutes {
  /// The splash screen route.
  static const splash = '/';

  /// The onboarding screen route.
  static const onboarding = '/onboarding';

  /// The route that decides between onboarding or home screen.
  static const onboardingOrHome = '/onboarding_or_home';

  /// The login screen route.
  static const login = '/login';

  /// The home screen route.
  static const mainHomeScreen = '/main_home';

  static const homeScreen = '/home';

  /// The forgot password screen route.
  static const forgotPassword = '/forgot_password';

  /// The schedule screen route.
  static const String schedule = '/schedule';

  /// The profile screen route.
  static const String profile = '/profile';

  /// The more options screen route.
  static const String more = '/more';

  /// The PDF screen route.
  static const String pdfScreen = '/pdf_screen';

  /// The PDF viewer screen route.
  static const String pdfViewer = '/pdf_viewer';

  /// The video screen route.
  static const String videoScreen = '/video_screen';

  /// The chats screen route.
  static const String chats = '/chats';

  /// The chat screen route.
  static const String chat = '/chat';

  /// The role selection screen route.
  static const String roleSelection = '/role_selection';

  /// The lecture schedule screen route.
  static const lectureSchedule = '/lecture_schedule';

  /// The courses list screen route.
  static const coursesList = '/courses_list';

  /// The material viewer screen route.
  static const materialViewer = '/material_viewer';

  /// The test video player screen route.
  static const testVideoPlayer = '/test_video_player';

  /// The search screen route.
  static const search = '/search';

  /// The courses search screen route.
  static const coursesSearch = '/courses-search';
}
