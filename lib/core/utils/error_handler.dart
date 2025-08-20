// lib/core/utils/error_handler.dart
import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// Centralized error handling utility for the application
class ErrorHandler {
  /// Handle API errors from Dio
  static String handleDioError(DioException error) {
    String errorMessage = 'حدث خطأ غير متوقع';
    
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        errorMessage = 'انتهت مهلة الاتصال';
        break;
      case DioExceptionType.sendTimeout:
        errorMessage = 'انتهت مهلة إرسال البيانات';
        break;
      case DioExceptionType.receiveTimeout:
        errorMessage = 'انتهت مهلة استقبال البيانات';
        break;
      case DioExceptionType.badResponse:
        errorMessage = _handleHttpError(error.response?.statusCode);
        break;
      case DioExceptionType.cancel:
        errorMessage = 'تم إلغاء الطلب';
        break;
      case DioExceptionType.connectionError:
        errorMessage = 'خطأ في الاتصال بالإنترنت';
        break;
      case DioExceptionType.unknown:
        errorMessage = 'خطأ غير معروف';
        break;
      default:
        errorMessage = 'حدث خطأ غير متوقع';
    }
    
    // Log error in debug mode
    if (kDebugMode) {
      log('DioError: ${error.message}', name: 'ErrorHandler');
    }
    
    return errorMessage;
  }
  
  /// Handle HTTP status code errors
  static String _handleHttpError(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'طلب غير صحيح';
      case 401:
        return 'غير مصرح لك بالوصول';
      case 403:
        return 'ممنوع الوصول';
      case 404:
        return 'المورد غير موجود';
      case 500:
        return 'خطأ في الخادم';
      case 502:
        return 'خطأ في البوابة';
      case 503:
        return 'الخدمة غير متاحة';
      default:
        return 'خطأ في الخادم ($statusCode)';
    }
  }
  
  /// Handle general exceptions
  static String handleGeneralError(dynamic error) {
    if (error is DioException) {
      return handleDioError(error);
    }
    
    // Log error in debug mode
    if (kDebugMode) {
      log('GeneralError: $error', name: 'ErrorHandler');
    }
    
    return 'حدث خطأ غير متوقع';
  }
  
  /// Show error snackbar
  static void showErrorSnackbar(String message) {
    Get.snackbar(
      'خطأ',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Get.theme.colorScheme.error,
      colorText: Get.theme.colorScheme.onError,
      duration: const Duration(seconds: 3),
    );
  }
  
  /// Show success snackbar
  static void showSuccessSnackbar(String message) {
    Get.snackbar(
      'نجح',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Get.theme.colorScheme.primary,
      colorText: Get.theme.colorScheme.onPrimary,
      duration: const Duration(seconds: 2),
    );
  }
  
  /// Log error for debugging
  static void logError(String message, {dynamic error, StackTrace? stackTrace}) {
    if (kDebugMode) {
      log(message, error: error, stackTrace: stackTrace, name: 'ErrorHandler');
    }
  }
}
