// lib/core/services/permission_service.dart
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:flutter/foundation.dart' show kIsWeb;

/// خدمة إدارة الأذونات مع دعم الحوارات الأصلية للنظام
class PermissionService {
  static const String _logTag = 'PermissionService';

  /// طلب إذن التخزين مع عرض الحوار الأصلي
  static Future<PermissionResult> requestStoragePermission({
    String? customMessage,
    bool showRationale = true,
  }) async {
    log('$_logTag: Requesting storage permission');

    // المتصفح لا يمنح أذونات تخزين من نوع أندرويد
    if (kIsWeb) return PermissionResult.granted();

    // تحديد الإذن المناسب حسب إصدار Android
    ph.Permission permission = _getStoragePermission();

    // التحقق من الحالة الحالية للإذن
    ph.PermissionStatus currentStatus = await permission.status;
    log('$_logTag: Current permission status: $currentStatus');

    // إذا كان الإذن ممنوحاً بالفعل
    if (currentStatus.isGranted) {
      return PermissionResult.granted();
    }

    // إذا كان الإذن مرفوضاً نهائياً، توجيه المستخدم للإعدادات
    if (currentStatus.isPermanentlyDenied) {
      return await _handlePermanentlyDenied(
        permission: permission,
        message: customMessage ??
            'يحتاج التطبيق إلى إذن الوصول للملفات لتنزيل ورفع المواد الدراسية.',
      );
    }

    // إذا كان الإذن مرفوضاً ولكن يمكن طلبه مرة أخرى
    if (currentStatus.isDenied && showRationale) {
      final shouldRequest = await _showPermissionRationale(
        message: customMessage ??
            'يحتاج التطبيق إلى إذن الوصول للملفات لتنزيل ورفع المواد الدراسية.',
      );

      if (!shouldRequest) {
        return PermissionResult.denied('المستخدم رفض منح الإذن');
      }
    }

    // طلب الإذن من النظام (يعرض الحوار الأصلي)
    log('$_logTag: Requesting permission from system');
    final result = await permission.request();
    log('$_logTag: Permission request result: $result');

    return _mapPermissionStatus(result);
  }

  /// طلب إذن الكاميرا لرفع الصور
  static Future<PermissionResult> requestCameraPermission({
    String? customMessage,
  }) async {
    log('$_logTag: Requesting camera permission');

    if (kIsWeb) return PermissionResult.granted();

    ph.PermissionStatus status = await ph.Permission.camera.status;

    if (status.isGranted) {
      return PermissionResult.granted();
    }

    if (status.isPermanentlyDenied) {
      return await _handlePermanentlyDenied(
        permission: ph.Permission.camera,
        message:
            customMessage ?? 'يحتاج التطبيق إلى إذن الكاميرا لالتقاط الصور.',
      );
    }

    if (status.isDenied) {
      final shouldRequest = await _showPermissionRationale(
        message:
            customMessage ?? 'يحتاج التطبيق إلى إذن الكاميرا لالتقاط الصور.',
      );

      if (!shouldRequest) {
        return PermissionResult.denied('المستخدم رفض منح الإذن');
      }
    }

    final result = await ph.Permission.camera.request();
    return _mapPermissionStatus(result);
  }

  /// طلب أذونات متعددة
  static Future<Map<ph.Permission, PermissionResult>>
      requestMultiplePermissions(
    List<ph.Permission> permissions, {
    String? customMessage,
  }) async {
    log('$_logTag: Requesting multiple permissions: $permissions');

    final results = <ph.Permission, PermissionResult>{};

    for (final permission in permissions) {
      switch (permission) {
        case ph.Permission.storage:
        case ph.Permission.manageExternalStorage:
        case ph.Permission.photos:
          results[permission] = await requestStoragePermission(
            customMessage: customMessage,
          );
          break;
        case ph.Permission.camera:
          results[permission] = await requestCameraPermission(
            customMessage: customMessage,
          );
          break;
        default:
          final status = await permission.request();
          results[permission] = _mapPermissionStatus(status);
      }
    }

    return results;
  }

  /// التحقق من حالة إذن معين
  static Future<bool> isPermissionGranted(ph.Permission permission) async {
    final status = await permission.status;
    return status.isGranted;
  }

  /// فتح إعدادات التطبيق
  static Future<bool> openAppSettings() async {
    log('$_logTag: Opening app settings');
    return await ph.openAppSettings();
  }

  // ===== دوال مساعدة خاصة =====

  /// تحديد إذن التخزين المناسب حسب إصدار Android
  static ph.Permission _getStoragePermission() {
    if (!kIsWeb && Platform.isAndroid) {
      // Android 13+ يستخدم أذونات محددة للوسائط
      return ph.Permission.photos; // للصور والفيديوهات
    }
    return ph.Permission.storage;
  }

  /// معالجة الإذن المرفوض نهائياً
  static Future<PermissionResult> _handlePermanentlyDenied({
    required ph.Permission permission,
    required String message,
  }) async {
    log('$_logTag: Permission permanently denied, showing settings dialog');

    final shouldOpenSettings = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('إذن مطلوب'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message),
            const SizedBox(height: 16),
            const Text(
              'تم رفض هذا الإذن نهائياً. يرجى الذهاب إلى إعدادات التطبيق لمنح الإذن يدوياً.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            child: const Text('فتح الإعدادات'),
          ),
        ],
      ),
      barrierDismissible: false,
    );

    if (shouldOpenSettings == true) {
      final opened = await ph.openAppSettings();
      if (opened) {
        // انتظار قصير ثم التحقق من الإذن مرة أخرى
        await Future.delayed(const Duration(seconds: 1));
        final newStatus = await permission.status;
        return _mapPermissionStatus(newStatus);
      }
    }

    return PermissionResult.permanentlyDenied('الإذن مرفوض نهائياً');
  }

  /// عرض حوار توضيح سبب الحاجة للإذن
  static Future<bool> _showPermissionRationale({
    required String message,
  }) async {
    log('$_logTag: Showing permission rationale');

    final result = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('إذن مطلوب'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.info_outline,
              size: 48,
              color: Colors.blue,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('لا، شكراً'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            child: const Text('منح الإذن'),
          ),
        ],
      ),
      barrierDismissible: false,
    );

    return result ?? false;
  }

  /// تحويل حالة الإذن إلى نتيجة مفصلة
  static PermissionResult _mapPermissionStatus(ph.PermissionStatus status) {
    switch (status) {
      case ph.PermissionStatus.granted:
        return PermissionResult.granted();
      case ph.PermissionStatus.denied:
        return PermissionResult.denied('الإذن مرفوض');
      case ph.PermissionStatus.permanentlyDenied:
        return PermissionResult.permanentlyDenied('الإذن مرفوض نهائياً');
      case ph.PermissionStatus.restricted:
        return PermissionResult.denied('الإذن مقيد');
      case ph.PermissionStatus.limited:
        return PermissionResult.granted('الإذن محدود');
      case ph.PermissionStatus.provisional:
        return PermissionResult.granted('الإذن مؤقت');
    }
  }
}

/// نتيجة طلب الإذن
class PermissionResult {
  final bool isGranted;
  final bool isPermanentlyDenied;
  final String? message;

  const PermissionResult._({
    required this.isGranted,
    required this.isPermanentlyDenied,
    this.message,
  });

  factory PermissionResult.granted([String? message]) {
    return PermissionResult._(
      isGranted: true,
      isPermanentlyDenied: false,
      message: message,
    );
  }

  factory PermissionResult.denied(String message) {
    return PermissionResult._(
      isGranted: false,
      isPermanentlyDenied: false,
      message: message,
    );
  }

  factory PermissionResult.permanentlyDenied(String message) {
    return PermissionResult._(
      isGranted: false,
      isPermanentlyDenied: true,
      message: message,
    );
  }

  bool get isDenied => !isGranted && !isPermanentlyDenied;

  @override
  String toString() {
    return 'PermissionResult(isGranted: $isGranted, isPermanentlyDenied: $isPermanentlyDenied, message: $message)';
  }
}
