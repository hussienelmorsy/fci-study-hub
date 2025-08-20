// lib/presentation/controllers/courses_list_controller.dart
import 'dart:developer';
import 'package:get/get.dart';
import 'package:fci_app_new/data/models/course_model.dart'; //
import 'package:fci_app_new/domain/usecases/get_courses_by_major_use_case.dart'; //
import 'package:fci_app_new/domain/usecases/get_materials_by_course_and_type_use_case.dart'; //
import 'package:dio/dio.dart'; //

class CoursesListController extends GetxController {
  final GetCoursesByMajorUseCase _getCoursesByMajorUseCase; //
  final GetMaterialsByCourseAndTypeUseCase _getMaterialsUseCase; //

  final RxList<CourseModel> courses = <CourseModel>[].obs; //
  final RxList<CourseModel> allCourses =
      <CourseModel>[].obs; // قائمة جميع المقررات الأصلية
  final RxList<CourseModel> filteredCourses =
      <CourseModel>[].obs; // قائمة المقررات المفلترة
  final RxBool isLoading = true.obs;
  final RxBool isSearching = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString majorId = ''.obs; // لتخزين الـ majorId الذي تم تمريره
  final RxString searchQuery = ''.obs; // نص البحث الحالي

  CoursesListController(
      this._getCoursesByMajorUseCase, this._getMaterialsUseCase); //

  @override
  void onInit() {
    super.onInit();
    // الحصول على majorId من الـ arguments عند تهيئة المتحكم
    if (Get.arguments is Map && Get.arguments.containsKey('majorId')) {
      //
      majorId.value = Get.arguments['majorId'] as String; //
      fetchCourses(majorId.value);
    } else {
      errorMessage('Major ID not provided.');
      isLoading(false);
    }
  }

  Future<void> fetchCourses(String majorId) async {
    isLoading(true);
    errorMessage('');
    try {
      final fetchedCourses = await _getCoursesByMajorUseCase.call(majorId); //

      // حساب عدد المحتويات لكل مقرر
      final coursesWithCounts = <CourseModel>[];
      for (final course in fetchedCourses) {
        final updatedCourse = await _calculateMaterialCounts(course);
        coursesWithCounts.add(updatedCourse);
      }

      allCourses.assignAll(coursesWithCounts); // حفظ جميع المقررات
      courses.assignAll(coursesWithCounts); // عرض جميع المقررات في البداية
      filteredCourses.assignAll(coursesWithCounts); // نسخة للفلترة
    } on DioException catch (e) {
      //
      errorMessage('خطأ في الشبكة/الـ API: ${e.message}'.tr);
      log('DioException in CoursesListController: $e');
    } catch (e) {
      errorMessage('حدث خطأ غير متوقع: ${e.toString()}'.tr);
      log('Unhandled error in CoursesListController: $e');
    } finally {
      isLoading(false);
    }
  }

  // دالة لحساب عدد المحتويات لكل نوع في المقرر
  Future<CourseModel> _calculateMaterialCounts(CourseModel course) async {
    try {
      // جلب عدد كل نوع من المحتويات
      final pdfs = await _getMaterialsUseCase.call(course.id, 'pdfs');
      final videos = await _getMaterialsUseCase.call(course.id, 'videos');
      final books = await _getMaterialsUseCase.call(course.id, 'books');
      final exams = await _getMaterialsUseCase.call(course.id, 'exams');

      // إنشاء مقرر جديد مع الأعداد المحدثة
      return CourseModel(
        id: course.id,
        title: course.title,
        doctorName: course.doctorName,
        majorId: course.majorId,
        levelId: course.levelId,
        subMajorId: course.subMajorId,
        examsCount: exams.length,
        pdfsCount: pdfs.length,
        booksCount: books.length,
        videosCount: videos.length,
      );
    } catch (e) {
      log('Error calculating material counts for course ${course.id}: $e');
      // في حالة الخطأ، أرجع المقرر كما هو مع الأعداد الافتراضية
      return course;
    }
  }

  // دوال البحث والفلترة
  void searchCourses(String query) {
    searchQuery.value = query;
    isSearching(true);

    // محاكاة تأخير البحث لتحسين تجربة المستخدم
    Future.delayed(const Duration(milliseconds: 300), () {
      if (query.isEmpty) {
        // إذا كان البحث فارغاً، أظهر جميع المقررات
        filteredCourses.assignAll(allCourses);
        courses.assignAll(allCourses);
      } else {
        // فلترة المقررات بناءً على اسم المقرر أو اسم الدكتور
        final filtered = allCourses.where((course) {
          final titleMatch =
              course.title.toLowerCase().contains(query.toLowerCase());
          final doctorMatch =
              course.doctorName?.toLowerCase().contains(query.toLowerCase()) ??
                  false;
          return titleMatch || doctorMatch;
        }).toList();

        filteredCourses.assignAll(filtered);
        courses.assignAll(filtered);
      }

      isSearching(false);
    });
  }

  void clearSearch() {
    searchQuery.value = '';
    filteredCourses.assignAll(allCourses);
    courses.assignAll(allCourses);
    isSearching(false);
  }

  // دالة للحصول على عدد نتائج البحث
  int get searchResultsCount => filteredCourses.length;

  // دالة للتحقق من وجود نتائج بحث
  bool get hasSearchResults =>
      searchQuery.isNotEmpty && filteredCourses.isNotEmpty;

  // دالة للتحقق من عدم وجود نتائج بحث
  bool get hasNoSearchResults =>
      searchQuery.isNotEmpty && filteredCourses.isEmpty;
}
