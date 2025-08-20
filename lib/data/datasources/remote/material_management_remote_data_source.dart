// lib/data/datasources/remote/material_management_remote_data_source.dart
import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:fci_app_new/data/api/api_service.dart';
import 'package:fci_app_new/core/services/local_asset_service.dart';
import 'package:path/path.dart' as path;

/// مصدر البيانات البعيد لإدارة المواد (رفع، حذف، تنزيل)
class MaterialManagementRemoteDataSource {
  final ApiService _apiService;

  MaterialManagementRemoteDataSource(this._apiService);

  /// رفع ملف جديد إلى مجلد معين (محاكاة محلية)
  Future<Map<String, dynamic>> uploadMaterial({
    required String folderId,
    required File file,
    required String materialName,
    String? description,
  }) async {
    try {
      log('MaterialManagementRemoteDataSource: Simulating upload of ${file.path} to folder $folderId');

      // محاكاة تأخير الشبكة
      await Future.delayed(const Duration(milliseconds: 1500));

      // الحصول على مجلد التطبيق المحلي
      final appDir = await getApplicationDocumentsDirectory();
      final uploadDir =
          Directory('${appDir.path}/uploaded_materials/$folderId');

      // إنشاء المجلد إذا لم يكن موجوداً
      if (!await uploadDir.exists()) {
        await uploadDir.create(recursive: true);
      }

      // نسخ الملف إلى مجلد الرفع المحلي
      final fileName = path.basename(file.path);
      final destinationPath = '${uploadDir.path}/$fileName';
      await file.copy(destinationPath);

      // حفظ معلومات الملف باستخدام LocalAssetService
      final fileId = DateTime.now().millisecondsSinceEpoch.toString();
      await LocalAssetService.saveUploadedFile(
        fileId: fileId,
        fileName: materialName,
        originalPath: destinationPath,
        folderId: folderId,
        description: description,
      );

      log('MaterialManagementRemoteDataSource: Local upload simulation successful');

      // إرجاع استجابة مشابهة للـ API
      return {
        'success': true,
        'message': 'تم رفع الملف بنجاح',
        'data': {
          'id': DateTime.now().millisecondsSinceEpoch.toString(),
          'name': materialName,
          'filename': fileName,
          'folder_id': folderId,
          'description': description,
          'uploaded_at': DateTime.now().toIso8601String(),
        }
      };
    } catch (e) {
      log('MaterialManagementRemoteDataSource: Local upload simulation error - $e');
      throw Exception('فشل في رفع الملف: ${e.toString()}');
    }
  }

  /// حذف ملف معين (محاكاة محلية)
  Future<bool> deleteMaterial(String materialId) async {
    try {
      log('MaterialManagementRemoteDataSource: Simulating deletion of material $materialId');

      // محاكاة تأخير الشبكة
      await Future.delayed(const Duration(milliseconds: 800));

      // حذف الملف باستخدام LocalAssetService
      final deleted = await LocalAssetService.deleteUploadedFile(materialId);

      if (deleted) {
        log('MaterialManagementRemoteDataSource: Local delete simulation successful');
        return true;
      } else {
        log('MaterialManagementRemoteDataSource: File not found in local storage');
        // حتى لو لم يكن الملف موجود محلياً، نعتبر الحذف ناجحاً
        return true;
      }
    } catch (e) {
      log('MaterialManagementRemoteDataSource: Local delete simulation error - $e');
      throw Exception('فشل في حذف الملف: ${e.toString()}');
    }
  }

  /// حذف عدة ملفات
  Future<Map<String, bool>> deleteMaterials(List<String> materialIds) async {
    final results = <String, bool>{};

    for (final materialId in materialIds) {
      try {
        final success = await deleteMaterial(materialId);
        results[materialId] = success;
      } catch (e) {
        log('MaterialManagementRemoteDataSource: Failed to delete $materialId - $e');
        results[materialId] = false;
      }
    }

    return results;
  }

  /// تنزيل ملف من الأصول المحلية
  Future<String> downloadMaterial({
    required String materialUrl,
    required String savePath,
    Function(int received, int total)? onProgress,
  }) async {
    try {
      log('MaterialManagementRemoteDataSource: Downloading asset $materialUrl to $savePath');

      // تحويل URL إلى مسار الأصول المحلية
      final assetPath = LocalAssetService.urlToAssetPath(materialUrl);

      log('MaterialManagementRemoteDataSource: Using asset path: $assetPath');

      // التحقق من وجود الملف في الأصول
      final assetExists = await LocalAssetService.assetExists(assetPath);
      if (!assetExists) {
        throw Exception('الملف غير موجود في الأصول: $assetPath');
      }

      // استخراج اسم الملف من مسار الحفظ
      final fileName = path.basename(savePath);

      // نسخ الملف من الأصول إلى مجلد التنزيل العام
      final result = await LocalAssetService.copyAssetToPublicDownloads(
        assetPath: assetPath,
        fileName: fileName,
        onProgress: onProgress,
      );

      log('MaterialManagementRemoteDataSource: Asset download successful');
      return result;
    } catch (e) {
      log('MaterialManagementRemoteDataSource: Asset download error - $e');
      throw Exception('فشل في تنزيل الملف: ${e.toString()}');
    }
  }

  /// تنزيل عدة ملفات
  Future<Map<String, String>> downloadMaterials({
    required Map<String, String> urlToPathMap, // materialId -> savePath
    Function(String materialId, int received, int total)? onProgress,
  }) async {
    final results = <String, String>{};

    for (final entry in urlToPathMap.entries) {
      final materialId = entry.key;
      final savePath = entry.value;

      try {
        final downloadedPath = await downloadMaterial(
          materialUrl: materialId, // يجب تحويل هذا إلى URL فعلي
          savePath: savePath,
          onProgress: onProgress != null
              ? (received, total) => onProgress(materialId, received, total)
              : null,
        );
        results[materialId] = downloadedPath;
      } catch (e) {
        log('MaterialManagementRemoteDataSource: Failed to download $materialId - $e');
        // لا نضيف النتيجة في حالة الفشل
      }
    }

    return results;
  }

  /// الحصول على معلومات مجلد معين
  Future<Map<String, dynamic>> getFolderInfo(String folderId) async {
    try {
      log('MaterialManagementRemoteDataSource: Getting folder info for $folderId');

      final response = await _apiService.get(
        'material-folder/$folderId',
      );

      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      log('MaterialManagementRemoteDataSource: Get folder info failed - ${e.message}');
      throw _handleDioException(e, 'فشل في الحصول على معلومات المجلد');
    } catch (e) {
      log('MaterialManagementRemoteDataSource: Unexpected folder info error - $e');
      throw Exception('حدث خطأ غير متوقع أثناء الحصول على معلومات المجلد');
    }
  }

  /// معالجة أخطاء Dio
  Exception _handleDioException(DioException e, String defaultMessage) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception('انتهت مهلة الاتصال. تحقق من اتصال الإنترنت');
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        if (statusCode == 401) {
          return Exception('غير مصرح لك بتنفيذ هذا الإجراء');
        } else if (statusCode == 403) {
          return Exception('ليس لديك صلاحية لتنفيذ هذا الإجراء');
        } else if (statusCode == 404) {
          return Exception('الملف أو المجلد غير موجود');
        } else if (statusCode == 413) {
          return Exception('حجم الملف كبير جداً');
        } else {
          return Exception('$defaultMessage (كود الخطأ: $statusCode)');
        }
      case DioExceptionType.cancel:
        return Exception('تم إلغاء العملية');
      case DioExceptionType.connectionError:
        return Exception('خطأ في الاتصال. تحقق من اتصال الإنترنت');
      default:
        return Exception(defaultMessage);
    }
  }
}
