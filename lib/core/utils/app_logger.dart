// lib/core/utils/app_logger.dart
import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';

/// Log levels
enum LogLevel { debug, info, warning, error, critical }

/// Centralized logging utility for the application
class AppLogger {
  static const String _appName = 'FCI_APP';

  /// Log a debug message
  static void debug(String message,
      {String? tag, dynamic error, StackTrace? stackTrace}) {
    _log(LogLevel.debug, message,
        tag: tag, error: error, stackTrace: stackTrace);
  }

  /// Log an info message
  static void info(String message,
      {String? tag, dynamic error, StackTrace? stackTrace}) {
    _log(LogLevel.info, message,
        tag: tag, error: error, stackTrace: stackTrace);
  }

  /// Log a warning message
  static void warning(String message,
      {String? tag, dynamic error, StackTrace? stackTrace}) {
    _log(LogLevel.warning, message,
        tag: tag, error: error, stackTrace: stackTrace);
  }

  /// Log an error message
  static void error(String message,
      {String? tag, dynamic error, StackTrace? stackTrace}) {
    _log(LogLevel.error, message,
        tag: tag, error: error, stackTrace: stackTrace);
  }

  /// Log a critical error message
  static void critical(String message,
      {String? tag, dynamic error, StackTrace? stackTrace}) {
    _log(LogLevel.critical, message,
        tag: tag, error: error, stackTrace: stackTrace);
  }

  /// Internal logging method
  static void _log(
    LogLevel level,
    String message, {
    String? tag,
    dynamic error,
    StackTrace? stackTrace,
  }) {
    // Only log in debug mode or for critical errors
    if (!kDebugMode && level != LogLevel.critical) {
      return;
    }

    final timestamp = DateTime.now().toIso8601String();
    final levelStr = level.name.toUpperCase();
    final tagStr = tag ?? _appName;
    final logMessage = '[$timestamp] [$levelStr] [$tagStr] $message';

    // Use appropriate logging method based on level
    switch (level) {
      case LogLevel.debug:
        developer.log(logMessage, name: tagStr, level: 500);
        break;
      case LogLevel.info:
        developer.log(logMessage, name: tagStr, level: 800);
        break;
      case LogLevel.warning:
        developer.log(logMessage, name: tagStr, level: 900);
        break;
      case LogLevel.error:
      case LogLevel.critical:
        developer.log(
          logMessage,
          name: tagStr,
          level: 1000,
          error: error,
          stackTrace: stackTrace,
        );
        break;
    }
  }

  /// Log API request
  static void apiRequest(String method, String url,
      {Map<String, dynamic>? data}) {
    if (kDebugMode) {
      final message = 'API Request: $method $url';
      if (data != null) {
        debug('$message\nData: $data', tag: 'API');
      } else {
        debug(message, tag: 'API');
      }
    }
  }

  /// Log API response
  static void apiResponse(String method, String url, int statusCode,
      {dynamic data}) {
    if (kDebugMode) {
      final message = 'API Response: $method $url - Status: $statusCode';
      if (data != null) {
        debug('$message\nResponse: $data', tag: 'API');
      } else {
        debug(message, tag: 'API');
      }
    }
  }

  /// Log navigation events
  static void navigation(String from, String to) {
    debug('Navigation: $from -> $to', tag: 'NAVIGATION');
  }

  /// Log user actions
  static void userAction(String action, {Map<String, dynamic>? details}) {
    if (details != null) {
      info('User Action: $action - Details: $details', tag: 'USER_ACTION');
    } else {
      info('User Action: $action', tag: 'USER_ACTION');
    }
  }

  /// Log performance metrics
  static void performance(String operation, int durationMs) {
    info('Performance: $operation took ${durationMs}ms', tag: 'PERFORMANCE');
  }

  /// Log authentication events
  static void auth(String event, {String? userId}) {
    if (userId != null) {
      info('Auth: $event for user $userId', tag: 'AUTH');
    } else {
      info('Auth: $event', tag: 'AUTH');
    }
  }

  /// Log file operations
  static void fileOperation(String operation, String path,
      {bool success = true}) {
    final status = success ? 'SUCCESS' : 'FAILED';
    info('File Operation: $operation - $path - $status', tag: 'FILE');
  }

  /// Log database operations
  static void database(String operation, {String? table, bool success = true}) {
    final status = success ? 'SUCCESS' : 'FAILED';
    final tableInfo = table != null ? ' on $table' : '';
    info('Database: $operation$tableInfo - $status', tag: 'DATABASE');
  }
}
