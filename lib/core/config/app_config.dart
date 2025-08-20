// lib/core/config/app_config.dart
import 'package:flutter/foundation.dart';

/// Application configuration settings
class AppConfig {
  // App Information
  static const String appName = 'FCI Hub';
  static const String appVersion = '1.0.0';
  static const String buildNumber = '1';
  
  // API Configuration
  static const String baseUrl = kDebugMode 
      ? 'https://api-dev.fcihub.com' 
      : 'https://api.fcihub.com';
  
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // Cache Configuration
  static const Duration cacheExpiration = Duration(hours: 24);
  static const int maxCacheSize = 100 * 1024 * 1024; // 100MB
  
  // File Configuration
  static const int maxFileSize = 50 * 1024 * 1024; // 50MB
  static const List<String> allowedImageTypes = ['jpg', 'jpeg', 'png', 'gif'];
  static const List<String> allowedVideoTypes = ['mp4', 'avi', 'mov', 'mkv'];
  static const List<String> allowedDocumentTypes = ['pdf', 'doc', 'docx', 'txt'];
  
  // UI Configuration
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration snackbarDuration = Duration(seconds: 3);
  static const double borderRadius = 12.0;
  static const double cardElevation = 4.0;
  
  // Performance Configuration
  static const int maxRetryAttempts = 3;
  static const Duration retryDelay = Duration(seconds: 2);
  static const int itemsPerPage = 20;
  
  // Security Configuration
  static const Duration sessionTimeout = Duration(hours: 24);
  static const int maxLoginAttempts = 5;
  static const Duration lockoutDuration = Duration(minutes: 15);
  
  // Feature Flags
  static const bool enableAnalytics = !kDebugMode;
  static const bool enableCrashReporting = !kDebugMode;
  static const bool enablePerformanceMonitoring = kDebugMode;
  static const bool enableDebugLogging = kDebugMode;
  
  // Offline Configuration
  static const Duration offlineRetryInterval = Duration(minutes: 5);
  static const int maxOfflineActions = 100;
  
  // Notification Configuration
  static const bool enablePushNotifications = true;
  static const bool enableInAppNotifications = true;
  
  // Download Configuration
  static const String downloadDirectory = 'FCIHUB';
  static const bool allowCellularDownloads = false;
  static const int maxConcurrentDownloads = 3;
  
  // Video Player Configuration
  static const bool autoPlay = false;
  static const bool showControls = true;
  static const Duration seekInterval = Duration(seconds: 10);
  
  // PDF Viewer Configuration
  static const bool enableTextSelection = true;
  static const bool enableAnnotations = false;
  static const double defaultZoomLevel = 1.0;
  
  // Search Configuration
  static const int minSearchLength = 2;
  static const Duration searchDebounce = Duration(milliseconds: 500);
  static const int maxSearchResults = 50;
  
  // Validation Rules
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;
  static const int maxUsernameLength = 50;
  static const int maxEmailLength = 254;
  
  // Environment specific configurations
  static bool get isProduction => !kDebugMode;
  static bool get isDevelopment => kDebugMode;
  
  // Get environment name
  static String get environment => kDebugMode ? 'development' : 'production';
  
  // Get full API URL
  static String getApiUrl(String endpoint) {
    return '$baseUrl$endpoint';
  }
  
  // Get app info string
  static String get appInfo => '$appName v$appVersion ($buildNumber)';
  
  // Check if file type is allowed
  static bool isFileTypeAllowed(String extension, String category) {
    switch (category.toLowerCase()) {
      case 'image':
        return allowedImageTypes.contains(extension.toLowerCase());
      case 'video':
        return allowedVideoTypes.contains(extension.toLowerCase());
      case 'document':
        return allowedDocumentTypes.contains(extension.toLowerCase());
      default:
        return false;
    }
  }
  
  // Get file size limit for category
  static int getFileSizeLimit(String category) {
    switch (category.toLowerCase()) {
      case 'video':
        return maxFileSize * 2; // 100MB for videos
      default:
        return maxFileSize;
    }
  }
  
  // Debug configurations
  static const bool showPerformanceOverlay = false;
  static const bool showSemanticsDebugger = false;
  static const bool debugShowCheckedModeBanner = false;
}
