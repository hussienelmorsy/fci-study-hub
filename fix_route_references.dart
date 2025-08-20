// Script to fix all route references to use new camelCase naming
import 'dart:io';

void main() async {
  final routeMapping = {
    'AppRoutes.SPLASH': 'AppRoutes.splash',
    'AppRoutes.ONBOARDING': 'AppRoutes.onboarding',
    'AppRoutes.ONBOARDING_OR_HOME': 'AppRoutes.onboardingOrHome',
    'AppRoutes.LOGIN': 'AppRoutes.login',
    'AppRoutes.MAIN_HOME_SCREEN': 'AppRoutes.mainHomeScreen',
    'AppRoutes.HOME_SCREEN': 'AppRoutes.homeScreen',
    'AppRoutes.FORGOT_PASSWORD': 'AppRoutes.forgotPassword',
    'AppRoutes.SCHEDULE': 'AppRoutes.schedule',
    'AppRoutes.PROFILE': 'AppRoutes.profile',
    'AppRoutes.MORE': 'AppRoutes.more',
    'AppRoutes.PDF_SCREEN': 'AppRoutes.pdfScreen',
    'AppRoutes.PDF_VIEWER': 'AppRoutes.pdfViewer',
    'AppRoutes.VIDEO_SCREEN': 'AppRoutes.videoScreen',
    'AppRoutes.CHATS': 'AppRoutes.chats',
    'AppRoutes.CHAT': 'AppRoutes.chat',
    'AppRoutes.ROLE_SELECTION': 'AppRoutes.roleSelection',
    'AppRoutes.LECTURE_SCHEDULE': 'AppRoutes.lectureSchedule',
    'AppRoutes.COURSES_LIST': 'AppRoutes.coursesList',
    'AppRoutes.MATERIAL_VIEWER': 'AppRoutes.materialViewer',
    'AppRoutes.TEST_VIDEO_PLAYER': 'AppRoutes.testVideoPlayer',
    'AppRoutes.SEARCH': 'AppRoutes.search',
    'AppRoutes.COURSES_SEARCH': 'AppRoutes.coursesSearch',
  };

  final libDirectory = Directory('lib');
  await processDirectory(libDirectory, routeMapping);
  print('Route references updated successfully!');
}

Future<void> processDirectory(Directory directory, Map<String, String> routeMapping) async {
  await for (final entity in directory.list(recursive: true)) {
    if (entity is File && entity.path.endsWith('.dart')) {
      await processFile(entity, routeMapping);
    }
  }
}

Future<void> processFile(File file, Map<String, String> routeMapping) async {
  try {
    String content = await file.readAsString();
    bool modified = false;

    for (final entry in routeMapping.entries) {
      if (content.contains(entry.key)) {
        content = content.replaceAll(entry.key, entry.value);
        modified = true;
      }
    }

    if (modified) {
      await file.writeAsString(content);
      print('Updated: ${file.path}');
    }
  } catch (e) {
    print('Error processing ${file.path}: $e');
  }
}
