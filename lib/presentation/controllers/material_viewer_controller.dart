// lib/presentation/controllers/material_viewer_controller.dart
import 'dart:developer';
import 'dart:io';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'package:fci_app_new/core/services/permission_service.dart';
import 'package:fci_app_new/data/models/material_item_model.dart'; //
import 'package:fci_app_new/data/models/selection_state_model.dart';
import 'package:fci_app_new/data/datasources/remote/material_management_remote_data_source.dart';
import 'package:fci_app_new/domain/usecases/get_materials_by_course_and_type_use_case.dart'; //
import 'package:fci_app_new/domain/repository/auth_repository.dart'; // // لجلب دور المستخدم
import 'package:dio/dio.dart'; //
import 'package:flutter/foundation.dart' show kIsWeb;

class MaterialViewerController extends GetxController {
  final GetMaterialsByCourseAndTypeUseCase _getMaterialsUseCase;
  final AuthRepository _authRepository;
  final MaterialManagementRemoteDataSource _materialManagementDataSource;

  final RxList<MaterialItemModel> currentMaterials = <MaterialItemModel>[].obs;
  final RxList<MaterialItemModel> allMaterials =
      <MaterialItemModel>[].obs; // قائمة جميع المواد الأصلية
  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;
  final RxString currentCourseId = ''.obs;
  final RxString currentMaterialType = ''.obs;
  final RxBool isTeacher = false.obs;

  // متغيرات البحث
  final RxString searchQuery = ''.obs;
  final RxBool isSearching = false.obs;

  // حالة التحديد والإجراءات
  final Rx<SelectionStateModel> selectionState =
      const SelectionStateModel().obs;
  final RxBool isUploading = false.obs;
  final RxBool isDeleting = false.obs;
  final RxMap<String, double> downloadProgress = <String, double>{}.obs;

  MaterialViewerController(
    this._getMaterialsUseCase,
    this._authRepository,
    this._materialManagementDataSource,
  );

  @override
  void onInit() {
    super.onInit();
    _checkUserRole();
    // الحصول على courseId والنوع الأولي من الـ arguments
    if (Get.arguments is Map) {
      currentCourseId.value = Get.arguments['courseId'] as String? ?? '';
      currentMaterialType.value =
          Get.arguments['materialType'] as String? ?? 'pdfs'; // افتراضياً pdfs
    } else {
      errorMessage('Course ID or material type not provided.');
      isLoading(false);
    }
  }

  // التحقق من دور المستخدم (طالب/مدرس)
  Future<void> _checkUserRole() async {
    final role = await _authRepository.getUserRole(); //
    isTeacher.value = (role == 'admin'); // إذا كان الدور 'admin' فهو مدرس
    log('MaterialViewerController: User role is ${role}, isTeacher: ${isTeacher.value}');
  }

  // جلب المواد بناءً على نوع المادة (pdf, video, etc.)
  Future<void> fetchMaterials(String materialType,
      {bool forceRefresh = false}) async {
    // تحديث التبويب النشط فقط إذا كان هناك تغيير أو إجبار التحديث
    if (currentMaterialType.value != materialType ||
        currentMaterials.isEmpty ||
        forceRefresh) {
      currentMaterialType.value = materialType;
      isLoading(true);
      errorMessage('');

      // مسح القائمة الحالية قبل جلب الجديد لضمان التحديث
      currentMaterials.clear();

      try {
        final fetchedMaterials = await _getMaterialsUseCase.call(
            currentCourseId.value, materialType); //

        // حفظ جميع المواد في allMaterials
        allMaterials.assignAll(fetchedMaterials);

        // استخدام assignAll لضمان تحديث الـ RxList وإشعار المراقبين
        currentMaterials.assignAll(fetchedMaterials);

        log('MaterialViewerController: Fetched ${fetchedMaterials.length} $materialType items.');

        // إشعار صريح للمراقبين بالتحديث
        currentMaterials.refresh();
      } on DioException catch (e) {
        //
        errorMessage('خطأ في الشبكة/الـ API: ${e.message}'.tr);
        log('DioException in MaterialViewerController.fetchMaterials: $e');
      } catch (e) {
        errorMessage('حدث خطأ غير متوقع: ${e.toString()}'.tr);
        log('Unhandled error in MaterialViewerController.fetchMaterials: $e');
      } finally {
        isLoading(false);
      }
    }
  }

  // دالة مساعدة لتصفية المواد المعروضة حالياً (reactive)
  List<MaterialItemModel> getMaterialsForType(String type) {
    // إذا كان هناك بحث نشط، نبحث في جميع المواد
    if (searchQuery.value.isNotEmpty) {
      return allMaterials
          .where((material) =>
              material.type == type &&
              (material.title
                      .toLowerCase()
                      .contains(searchQuery.value.toLowerCase()) ||
                  (material.doctorName
                          ?.toLowerCase()
                          .contains(searchQuery.value.toLowerCase()) ??
                      false) ||
                  (material.description
                          ?.toLowerCase()
                          .contains(searchQuery.value.toLowerCase()) ??
                      false)))
          .toList();
    }

    // إذا لم يكن هناك بحث، نعرض المواد الحالية
    return currentMaterials.where((material) => material.type == type).toList();
  }

  // دوال البحث والفلترة
  void searchMaterials(String query) {
    searchQuery.value = query;
    isSearching(true);

    // محاكاة تأخير البحث لتحسين تجربة المستخدم
    Future.delayed(const Duration(milliseconds: 300), () {
      if (query.isEmpty) {
        // إذا كان البحث فارغاً، أظهر جميع المواد
        currentMaterials.assignAll(allMaterials);
      } else {
        // فلترة المواد بناءً على العنوان أو اسم الدكتور أو الوصف
        final filtered = allMaterials.where((material) {
          final titleMatch =
              material.title.toLowerCase().contains(query.toLowerCase());
          final doctorMatch = material.doctorName
                  ?.toLowerCase()
                  .contains(query.toLowerCase()) ??
              false;
          final descriptionMatch = material.description
                  ?.toLowerCase()
                  .contains(query.toLowerCase()) ??
              false;
          return titleMatch || doctorMatch || descriptionMatch;
        }).toList();

        currentMaterials.assignAll(filtered);
      }

      isSearching(false);
      currentMaterials.refresh(); // إشعار المراقبين بالتحديث
    });
  }

  void clearSearch() {
    searchQuery.value = '';
    currentMaterials.assignAll(allMaterials);
    currentMaterials.refresh();
  }

  // ===== دوال التحديث المحلي للـ UI =====

  /// إضافة مادة جديدة للقائمة المحلية فوراً
  void _addMaterialToLocalList(MaterialItemModel material) {
    currentMaterials.add(material);
    allMaterials.add(material); // إضافة للقائمة الأصلية أيضاً
    currentMaterials.refresh(); // إشعار المراقبين
    allMaterials.refresh();
    log('MaterialViewerController: Added material ${material.title} to local list');
  }

  /// حذف عدة مواد من القائمة المحلية فوراً
  void _removeMaterialsFromLocalList(List<String> materialIds) {
    currentMaterials
        .removeWhere((material) => materialIds.contains(material.id));
    allMaterials.removeWhere((material) =>
        materialIds.contains(material.id)); // حذف من القائمة الأصلية أيضاً
    currentMaterials.refresh(); // إشعار المراقبين
    allMaterials.refresh();
    log('MaterialViewerController: Removed ${materialIds.length} materials from local list');
  }

  /// تحديث مادة في القائمة المحلية فوراً
  void _updateMaterialInLocalList(MaterialItemModel updatedMaterial) {
    final index = currentMaterials
        .indexWhere((material) => material.id == updatedMaterial.id);
    if (index != -1) {
      currentMaterials[index] = updatedMaterial;
      currentMaterials.refresh(); // إشعار المراقبين
    }

    // تحديث في القائمة الأصلية أيضاً
    final allIndex = allMaterials
        .indexWhere((material) => material.id == updatedMaterial.id);
    if (allIndex != -1) {
      allMaterials[allIndex] = updatedMaterial;
      allMaterials.refresh();
    }

    log('MaterialViewerController: Updated material ${updatedMaterial.title} in local list');
  }

  // ===== دوال إدارة حالة التحديد =====

  /// تفعيل وضع التحديد مع تحديد الإجراء
  void enableSelectionMode(String action) {
    selectionState.value = selectionState.value.enableSelectionMode(action);
  }

  /// إلغاء وضع التحديد
  void disableSelectionMode() {
    selectionState.value = selectionState.value.disableSelectionMode();
  }

  /// تبديل تحديد عنصر
  void toggleItemSelection(MaterialItemModel item) {
    selectionState.value = selectionState.value.toggleItemSelection(item);
  }

  /// تحديد جميع العناصر
  void selectAllItems() {
    selectionState.value =
        selectionState.value.selectAllItems(currentMaterials);
  }

  /// إلغاء تحديد جميع العناصر
  void clearSelection() {
    selectionState.value = selectionState.value.clearSelection();
  }

  // ===== دوال الإجراءات =====

  /// رفع ملف جديد
  Future<void> uploadMaterial() async {
    if (!isTeacher.value) {
      Get.snackbar('خطأ', 'ليس لديك صلاحية لرفع الملفات');
      return;
    }

    try {
      // طلب إذن التخزين أولاً
      final permissionResult = await PermissionService.requestStoragePermission(
        customMessage:
            'يحتاج التطبيق إلى إذن الوصول للملفات لرفع المواد الدراسية.',
      );

      if (!permissionResult.isGranted) {
        _handlePermissionDenied(permissionResult, 'رفع الملفات');
        return;
      }

      // تحديد نوع الملفات المسموحة حسب نوع المادة الحالي
      List<String> allowedExtensions = _getAllowedExtensions();

      // فتح منتقي الملفات
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = File(result.files.first.path!);
        final fileName = result.files.first.name;

        isUploading.value = true;

        // رفع الملف
        final uploadResult = await _materialManagementDataSource.uploadMaterial(
          folderId: currentCourseId.value, // يجب تحديد المجلد الصحيح
          file: file,
          materialName: fileName,
        );

        // إنشاء عنصر جديد وإضافته للقائمة المحلية فوراً
        final newMaterial = MaterialItemModel(
          id: uploadResult['data']['id'] ??
              DateTime.now().millisecondsSinceEpoch.toString(),
          title: fileName.split('.').first, // اسم الملف بدون الامتداد
          url:
              'local://uploaded/${uploadResult['data']['id']}', // رابط محلي مؤقت
          type: currentMaterialType.value,
          canEdit: true,
          canDelete: true,
        );

        // إضافة العنصر للقائمة المحلية فوراً
        _addMaterialToLocalList(newMaterial);

        Get.snackbar(
          'نجح',
          'تم رفع الملف بنجاح',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );

        // إعادة تحميل المواد في الخلفية للتأكد من التزامن
        await fetchMaterials(currentMaterialType.value, forceRefresh: true);
      }
    } catch (e) {
      log('Error uploading material: $e');
      Get.snackbar(
        'خطأ',
        'فشل في رفع الملف: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
    } finally {
      isUploading.value = false;
    }
  }

  /// حذف المواد المحددة (يتطلب تأكيد من UI)
  Future<void> deleteSelectedMaterials() async {
    if (!isTeacher.value) {
      Get.snackbar('خطأ', 'ليس لديك صلاحية لحذف الملفات');
      return;
    }

    final selectedItems = selectionState.value.selectedItems;
    if (selectedItems.isEmpty) {
      Get.snackbar('تنبيه', 'لم يتم تحديد أي ملفات للحذف');
      return;
    }

    // طلب تأكيد من UI
    final confirmed = await _showDeleteConfirmationDialog(selectedItems.length);

    if (confirmed == true) {
      await _performDelete(selectedItems);
    }
  }

  /// عرض حوار تأكيد الحذف
  Future<bool?> _showDeleteConfirmationDialog(int itemCount) async {
    return await Get.dialog<bool>(
      AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف $itemCount ملف؟'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  /// تنفيذ عملية الحذف
  Future<void> _performDelete(List<MaterialItemModel> selectedItems) async {
    try {
      isDeleting.value = true;

      final materialIds = selectedItems.map((item) => item.id).toList();

      // تحديث الـ UI فوراً قبل العملية الفعلية
      _removeMaterialsFromLocalList(materialIds);

      final results =
          await _materialManagementDataSource.deleteMaterials(materialIds);

      final successCount = results.values.where((success) => success).length;
      final failCount = results.length - successCount;

      if (failCount == 0) {
        Get.snackbar(
          'نجح',
          'تم حذف جميع الملفات بنجاح',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'تحذير',
          'تم حذف $successCount ملف، فشل في حذف $failCount ملف',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );

        // في حالة الفشل الجزئي، نعيد تحميل البيانات للتأكد من التزامن
        await fetchMaterials(currentMaterialType.value, forceRefresh: true);
      }

      // إلغاء وضع التحديد
      disableSelectionMode();
    } catch (e) {
      log('Error deleting materials: $e');
      Get.snackbar('خطأ', 'فشل في حذف الملفات: ${e.toString()}');
    } finally {
      isDeleting.value = false;
    }
  }

  /// تعديل مادة (تحديث العنوان)
  Future<void> editMaterial(MaterialItemModel material, String newTitle) async {
    if (!isTeacher.value) {
      Get.snackbar('خطأ', 'ليس لديك صلاحية لتعديل الملفات');
      return;
    }

    try {
      // إنشاء نسخة محدثة من المادة
      final updatedMaterial = MaterialItemModel(
        id: material.id,
        title: newTitle,
        url: material.url,
        type: material.type,
        canEdit: material.canEdit,
        canDelete: material.canDelete,
      );

      // تحديث الـ UI فوراً
      _updateMaterialInLocalList(updatedMaterial);

      // محاكاة تحديث في الخلفية (يمكن استبدالها بـ API call حقيقي)
      await Future.delayed(const Duration(milliseconds: 500));

      Get.snackbar(
        'نجح',
        'تم تحديث العنوان بنجاح',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );

      log('MaterialViewerController: Updated material ${material.id} title to: $newTitle');
    } catch (e) {
      log('Error editing material: $e');
      Get.snackbar(
        'خطأ',
        'فشل في تحديث العنوان: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );

      // في حالة الفشل، نعيد تحميل البيانات
      await fetchMaterials(currentMaterialType.value, forceRefresh: true);
    }
  }

  /// تنزيل المواد المحددة
  Future<void> downloadSelectedMaterials() async {
    final selectedItems = selectionState.value.selectedItems;
    if (selectedItems.isEmpty) {
      Get.snackbar('تنبيه', 'لم يتم تحديد أي ملفات للتنزيل');
      return;
    }

    try {
      // طلب إذن التخزين مع الحوار الأصلي
      final permissionResult = await PermissionService.requestStoragePermission(
        customMessage:
            'يحتاج التطبيق إلى إذن الوصول للملفات لتنزيل المواد الدراسية.',
      );

      if (!permissionResult.isGranted) {
        _handlePermissionDenied(permissionResult, 'تنزيل الملفات');
        return;
      }

      // الحصول على مجلد التنزيل العام
      final downloadDir = await _getPublicDownloadDirectory();
      if (downloadDir == null) {
        Get.snackbar(
          'خطأ',
          'لا يمكن الوصول إلى مجلد التنزيل',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      // عرض رسالة بداية التنزيل
      Get.snackbar(
        'جاري التنزيل',
        'بدء تنزيل ${selectedItems.length} ملف...',
        backgroundColor: Colors.blue,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );

      int successCount = 0;
      int failCount = 0;

      // تنزيل كل ملف
      for (final item in selectedItems) {
        try {
          downloadProgress[item.id] = 0.0;

          // تنظيف اسم الملف من الأحرف الخاصة
          final cleanTitle = _sanitizeFileName(item.title);
          final fileName = '$cleanTitle.${_getFileExtension(item.type)}';
          final savePath = '${downloadDir.path}/$fileName';

          await _materialManagementDataSource.downloadMaterial(
            materialUrl: item.url,
            savePath: savePath,
            onProgress: (received, total) {
              if (total > 0) {
                downloadProgress[item.id] = received / total;
              }
            },
          );

          downloadProgress[item.id] = 1.0;
          successCount++;
        } catch (e) {
          log('Error downloading ${item.title}: $e');
          downloadProgress.remove(item.id);
          failCount++;
        }
      }

      // عرض نتيجة التنزيل
      if (failCount == 0) {
        Get.snackbar(
          'نجح',
          'تم تنزيل جميع الملفات بنجاح إلى مجلد FCI_Downloads',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );
      } else {
        Get.snackbar(
          'مكتمل جزئياً',
          'تم تنزيل $successCount ملف، فشل في تنزيل $failCount ملف',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );
      }

      // إلغاء وضع التحديد
      disableSelectionMode();
      downloadProgress.clear();
    } catch (e) {
      log('Error downloading materials: $e');
      Get.snackbar(
        'خطأ',
        'فشل في تنزيل الملفات: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
      downloadProgress.clear();
    }
  }

  /// تنفيذ الإجراء الحالي
  Future<void> executeCurrentAction() async {
    final currentAction = selectionState.value.currentAction;

    switch (currentAction) {
      case 'download':
        await downloadSelectedMaterials();
        break;
      case 'delete':
        await deleteSelectedMaterials();
        break;
      case 'upload':
        await uploadMaterial();
        break;
      default:
        Get.snackbar('خطأ', 'إجراء غير معروف');
    }
  }

  // ===== دوال مساعدة =====

  /// الحصول على الامتدادات المسموحة حسب نوع المادة
  List<String> _getAllowedExtensions() {
    switch (currentMaterialType.value) {
      case 'videos':
        return ['mp4', 'avi', 'mov', 'mkv'];
      case 'pdfs':
      case 'books':
      case 'exams':
        return ['pdf'];
      default:
        return ['pdf', 'mp4', 'doc', 'docx', 'ppt', 'pptx'];
    }
  }

  /// الحصول على امتداد الملف حسب نوع المادة
  String _getFileExtension(String materialType) {
    switch (materialType) {
      case 'videos':
        return 'mp4';
      case 'pdfs':
      case 'books':
      case 'exams':
        return 'pdf';
      default:
        return 'pdf';
    }
  }

  /// الحصول على قائمة الإجراءات المتاحة للمستخدم
  List<String> getAvailableActions() {
    if (isTeacher.value) {
      return ['download', 'delete', 'upload'];
    } else {
      return ['download'];
    }
  }

  /// التحقق من إمكانية تنفيذ إجراء معين
  bool canPerformAction(String action) {
    switch (action) {
      case 'download':
        return true; // جميع المستخدمين يمكنهم التنزيل
      case 'delete':
      case 'upload':
        return isTeacher.value; // المدرسون فقط
      default:
        return false;
    }
  }

  /// معالجة رفض الإذن
  void _handlePermissionDenied(PermissionResult result, String operation) {
    if (result.isPermanentlyDenied) {
      Get.snackbar(
        'إذن مطلوب',
        'تم رفض إذن $operation نهائياً. يرجى الذهاب إلى إعدادات التطبيق لمنح الإذن.',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        duration: const Duration(seconds: 6),
        mainButton: TextButton(
          onPressed: () => PermissionService.openAppSettings(),
          child: const Text(
            'فتح الإعدادات',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    } else {
      Get.snackbar(
        'إذن مطلوب',
        'يحتاج التطبيق إلى إذن الوصول للملفات لتنفيذ $operation.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    }
  }

  /// تنظيف اسم الملف من الأحرف الخاصة
  String _sanitizeFileName(String fileName) {
    // إزالة الأحرف الخاصة التي قد تسبب مشاكل في أسماء الملفات
    return fileName
        .replaceAll(RegExp(r'[<>:"/\\|?*]'), '_') // أحرف ممنوعة في Windows
        .replaceAll(RegExp(r'\s+'), '_') // استبدال المسافات بـ underscore
        .replaceAll(RegExp(r'_{2,}'), '_') // تقليل underscores المتعددة
        .trim();
  }

  /// الحصول على مجلد التنزيل العام مع إنشاء مجلد FCIHUB
  Future<Directory?> _getPublicDownloadDirectory() async {
    if (kIsWeb) return null;
    try {
      // الحصول على مجلد التنزيل العام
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
          log('MaterialViewerController: Could not get external downloads directory, using fallback - $e');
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
        log('MaterialViewerController: Created FCIHUB directory at ${fcihubDir.path}');
      }

      log('MaterialViewerController: Using download directory: ${fcihubDir.path}');
      return fcihubDir;
    } catch (e) {
      log('MaterialViewerController: Error getting public download directory - $e');
      return null;
    }
  }
}
