// lib/core/services/local_asset_service.dart
import 'dart:developer';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:path/path.dart' as path;
import 'package:flutter/foundation.dart' show kIsWeb;

/// خدمة إدارة الأصول المحلية والملفات المرفوعة
class LocalAssetService {
  static const String _logTag = 'LocalAssetService';
  static const String _uploadedFilesKey = 'uploaded_files';
  static const String _deletedFilesKey = 'deleted_files';

  /// التحقق من وجود ملف في الأصول
  static Future<bool> assetExists(String assetPath) async {
    try {
      await rootBundle.load(assetPath);
      return true;
    } catch (e) {
      log('$_logTag: Asset not found: $assetPath');
      return false;
    }
  }

  /// نسخ ملف من الأصول إلى مجلد التنزيل
  static Future<String> copyAssetToDownloads({
    required String assetPath,
    required String destinationPath,
    Function(int received, int total)? onProgress,
  }) async {
    if (kIsWeb) {
      throw Exception('تنزيل الملفات إلى الجهاز غير متاح في نسخة الويب.');
    }
    try {
      log('$_logTag: Copying asset $assetPath to $destinationPath');

      // قراءة الملف من الأصول
      final byteData = await rootBundle.load(assetPath);
      final bytes = byteData.buffer.asUint8List();

      // محاكاة تقدم النسخ
      if (onProgress != null) {
        final totalSize = bytes.length;
        const chunkSize = 8192; // 8KB chunks

        for (int i = 0; i < totalSize; i += chunkSize) {
          await Future.delayed(const Duration(milliseconds: 30));
          final received = (i + chunkSize).clamp(0, totalSize);
          onProgress(received, totalSize);
        }
      }

      // إنشاء المجلد إذا لم يكن موجوداً
      final file = File(destinationPath);
      await file.parent.create(recursive: true);

      // كتابة الملف
      await file.writeAsBytes(bytes);

      log('$_logTag: Asset copied successfully to $destinationPath');
      return destinationPath;
    } catch (e) {
      log('$_logTag: Error copying asset - $e');
      throw Exception('فشل في نسخ الملف: ${e.toString()}');
    }
  }

  /// حفظ معلومات ملف مرفوع
  static Future<void> saveUploadedFile({
    required String fileId,
    required String fileName,
    required String originalPath,
    required String folderId,
    String? description,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final fileInfo = {
        'id': fileId,
        'fileName': fileName,
        'originalPath': originalPath,
        'folderId': folderId,
        'description': description ?? '',
        'uploadedAt': DateTime.now().toIso8601String(),
      };

      // الحصول على قائمة الملفات المرفوعة
      final uploadedFiles = await getUploadedFiles();
      uploadedFiles[fileId] = fileInfo;

      // حفظ القائمة المحدثة
      final jsonString =
          uploadedFiles.entries.map((e) => '${e.key}:${e.value}').join('|');

      await prefs.setString(_uploadedFilesKey, jsonString);

      log('$_logTag: Saved uploaded file info for $fileName');
    } catch (e) {
      log('$_logTag: Error saving uploaded file info - $e');
    }
  }

  /// الحصول على قائمة الملفات المرفوعة
  static Future<Map<String, Map<String, String>>> getUploadedFiles() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_uploadedFilesKey) ?? '';

      if (jsonString.isEmpty) return {};

      final Map<String, Map<String, String>> uploadedFiles = {};
      final entries = jsonString.split('|');

      for (final entry in entries) {
        if (entry.contains(':')) {
          final parts = entry.split(':');
          if (parts.length >= 2) {
            final fileId = parts[0];
            final fileInfoStr = parts.sublist(1).join(':');

            // تحليل معلومات الملف (مبسط)
            uploadedFiles[fileId] = {'info': fileInfoStr};
          }
        }
      }

      return uploadedFiles;
    } catch (e) {
      log('$_logTag: Error getting uploaded files - $e');
      return {};
    }
  }

  /// حذف ملف مرفوع
  static Future<bool> deleteUploadedFile(String fileId) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // إضافة الملف لقائمة المحذوفات
      final deletedFiles = await getDeletedFiles();
      deletedFiles.add(fileId);

      await prefs.setStringList(_deletedFilesKey, deletedFiles);

      // إزالة الملف من قائمة المرفوعات
      final uploadedFiles = await getUploadedFiles();
      uploadedFiles.remove(fileId);

      final jsonString =
          uploadedFiles.entries.map((e) => '${e.key}:${e.value}').join('|');

      await prefs.setString(_uploadedFilesKey, jsonString);

      log('$_logTag: Deleted uploaded file $fileId');
      return true;
    } catch (e) {
      log('$_logTag: Error deleting uploaded file - $e');
      return false;
    }
  }

  /// الحصول على قائمة الملفات المحذوفة
  static Future<List<String>> getDeletedFiles() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(_deletedFilesKey) ?? [];
    } catch (e) {
      log('$_logTag: Error getting deleted files - $e');
      return [];
    }
  }

  /// التحقق من حذف ملف
  static Future<bool> isFileDeleted(String fileId) async {
    final deletedFiles = await getDeletedFiles();
    return deletedFiles.contains(fileId);
  }

  /// تحويل URL إلى مسار أصول محلي
  static String urlToAssetPath(String url) {
    // إزالة البروتوكول والدومين
    if (url.startsWith('http')) {
      final uri = Uri.parse(url);
      final pathSegments = uri.pathSegments;

      // البحث عن مجلد assets
      final assetIndex = pathSegments.indexOf('assets');
      if (assetIndex != -1) {
        return pathSegments.sublist(assetIndex).join('/');
      }
    }

    // إذا كان مسار نسبي بالفعل
    if (url.startsWith('assets/')) {
      return url;
    }

    // مسار افتراضي
    final fileName = path.basename(url);
    return 'assets/dummy/pdf/$fileName';
  }

  /// تنظيف البيانات المحلية
  static Future<void> clearLocalData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_uploadedFilesKey);
      await prefs.remove(_deletedFilesKey);

      log('$_logTag: Cleared local data');
    } catch (e) {
      log('$_logTag: Error clearing local data - $e');
    }
  }

  /// الحصول على حجم الملفات المحلية
  static Future<int> getLocalStorageSize() async {
    if (kIsWeb) return 0;
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final uploadDir = Directory('${appDir.path}/uploaded_materials');

      if (!await uploadDir.exists()) return 0;

      int totalSize = 0;
      await for (final entity in uploadDir.list(recursive: true)) {
        if (entity is File) {
          final stat = await entity.stat();
          totalSize += stat.size;
        }
      }

      return totalSize;
    } catch (e) {
      log('$_logTag: Error calculating storage size - $e');
      return 0;
    }
  }

  /// الحصول على مجلد التنزيل العام مع إنشاء مجلد FCIHUB
  static Future<Directory?> getPublicDownloadDirectory() async {
    if (kIsWeb) return null;
    try {
      String downloadsPath;

      if (Platform.isAndroid) {
        try {
          // محاولة الوصول للمجلد العام للتنزيل
          final directory = await getExternalStorageDirectory();
          if (directory != null) {
            // استخدام مجلد التنزيل العام المتوقع
            final publicDownloads = Directory('/storage/emulated/0/Download');
            if (await publicDownloads.exists()) {
              downloadsPath = publicDownloads.path;
            } else {
              // استخدام مجلد بديل في التخزين الخارجي
              downloadsPath = '${directory.path}/Downloads';
            }
          } else {
            return null;
          }
        } catch (e) {
          log('$_logTag: Could not get external downloads directory, using fallback - $e');
          // استخدام مجلد بديل إذا فشل الوصول للمجلد العام
          final directory = await getExternalStorageDirectory();
          if (directory == null) {
            return null;
          }
          downloadsPath = '${directory.path}/Downloads';
        }
      } else {
        // للمنصات الأخرى، استخدام مجلد المستندات
        final directory = await getApplicationDocumentsDirectory();
        downloadsPath = '${directory.path}/Downloads';
      }

      // إنشاء مجلد FCIHUB داخل مجلد التنزيل
      final fcihubDir = Directory('$downloadsPath/FCIHUB');

      if (!await fcihubDir.exists()) {
        await fcihubDir.create(recursive: true);
        log('$_logTag: Created FCIHUB directory at ${fcihubDir.path}');
      }

      log('$_logTag: Using download directory: ${fcihubDir.path}');
      return fcihubDir;
    } catch (e) {
      log('$_logTag: Error getting public download directory - $e');
      return null;
    }
  }

  /// نسخ ملف من الأصول إلى مجلد التنزيل العام
  static Future<String> copyAssetToPublicDownloads({
    required String assetPath,
    required String fileName,
    Function(int received, int total)? onProgress,
  }) async {
    try {
      log('$_logTag: Copying asset $assetPath to public downloads as $fileName');

      // الحصول على مجلد التنزيل العام
      final downloadDir = await getPublicDownloadDirectory();
      if (downloadDir == null) {
        throw Exception('لا يمكن الوصول إلى مجلد التنزيل');
      }

      final destinationPath = '${downloadDir.path}/$fileName';

      // نسخ الملف
      final result = await copyAssetToDownloads(
        assetPath: assetPath,
        destinationPath: destinationPath,
        onProgress: onProgress,
      );

      log('$_logTag: Asset copied successfully to public downloads: $result');
      return result;
    } catch (e) {
      log('$_logTag: Error copying asset to public downloads - $e');
      throw Exception('فشل في نسخ الملف إلى مجلد التنزيل: ${e.toString()}');
    }
  }
}
