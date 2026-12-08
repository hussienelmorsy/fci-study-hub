// lib/data/datasources/remote/academic_remote_data_source.dart
import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:fci_app_new/core/config/demo_mode.dart';
import 'package:fci_app_new/data/api/api_service.dart'; //
import 'package:fci_app_new/data/demo/demo_data.dart';
import 'package:fci_app_new/data/models/major_model.dart'; //
import 'package:fci_app_new/data/models/course_model.dart'; // استيراد CourseModel

class AcademicRemoteDataSource {
  final ApiService _apiService; //

  AcademicRemoteDataSource(this._apiService);

  /// يجلب جميع التخصصات (Majors) من الـ API
  Future<List<MajorModel>> getAllMajors() async {
    if (DemoMode.enabled) {
      await Future.delayed(const Duration(milliseconds: 300));
      return DemoData.majors().map(MajorModel.fromJson).toList();
    }

    try {
      final response = await _apiService.get('/major'); //
      log('AcademicRemoteDataSource: API Response for /major: ${response.statusCode}, Data: ${response.data}');

      if (response.statusCode == 200) {
        final List<dynamic> majorsJson =
            response.data['majors']; // بناءً على الاستجابة الفعلية
        return majorsJson.map((json) => MajorModel.fromJson(json)).toList();
      } else {
        throw ApiException(response.statusCode!, response.data.toString()); //
      }
    } on DioException catch (e) {
      log('DioException in AcademicRemoteDataSource.getAllMajors: $e');
      rethrow;
    } catch (e) {
      log('Error in AcademicRemoteDataSource.getAllMajors: $e');
      throw Exception('Failed to fetch all majors: $e');
    }
  }

  /// ينشئ تخصصاً (Major) جديداً في الـ API
  Future<MajorModel> createMajor(String title) async {
    try {
      final response = await _apiService.post(
        '/major', //
        data: {'title': title},
      );
      log('AcademicRemoteDataSource: API Response for Create Major: ${response.statusCode}, Data: ${response.data}');
      if (response.statusCode == 200) {
        return MajorModel.fromJson(
            response.data is Map && response.data.containsKey('data')
                ? response.data['data']
                : response.data); //
      } else {
        throw ApiException(response.statusCode!, response.data.toString()); //
      }
    } on DioException catch (e) {
      log('DioException in AcademicRemoteDataSource.createMajor: $e');
      rethrow;
    } catch (e) {
      log('Error in AcademicRemoteDataSource.createMajor: $e');
      throw Exception('Failed to create major: $e');
    }
  }

  /// يجلب تخصصاً (Major) معيناً بالـ ID من الـ API
  Future<MajorModel> getMajorById(String id) async {
    try {
      final response = await _apiService.get('/major/$id'); //
      log('AcademicRemoteDataSource: API Response for Get Major By ID: ${response.statusCode}, Data: ${response.data}');
      if (response.statusCode == 200) {
        return MajorModel.fromJson(
            response.data is Map && response.data.containsKey('data')
                ? response.data['data']
                : response.data); //
      } else {
        throw ApiException(response.statusCode!, response.data.toString()); //
      }
    } on DioException catch (e) {
      log('DioException in AcademicRemoteDataSource.getMajorById: $e');
      rethrow;
    } catch (e) {
      log('Error in AcademicRemoteDataSource.getMajorById: $e');
      throw Exception('Failed to get major by ID: $e');
    }
  }

  /// يجلب المقررات الدراسية (Courses) لتخصص معين من الـ API
  /// (نفترض أن API /course يدعم التصفية بواسطة majorId)
  Future<List<CourseModel>> getCoursesByMajorId(String majorId) async {
    try {
      // ** مؤقتاً: استخدام بيانات وهمية لتجربة المواد الجديدة **
      await Future.delayed(
          const Duration(milliseconds: 800)); // محاكاة تأخير الشبكة
      return _getMockCourses(majorId);

      // ** الكود الأصلي للـ API (معلق مؤقتاً) **
      // final response = await _apiService.get(
      //   '/course',
      //   queryParameters: {'majorId': majorId}, // تمرير majorId كـ query parameter
      // );
      // log('AcademicRemoteDataSource: API Response for /course?majorId=$majorId: ${response.statusCode}, Data: ${response.data}');

      // if (response.statusCode == 200) {
      //   final List<dynamic> coursesJson = response.data['courses'] ?? [];
      //   if (coursesJson == null || coursesJson.isEmpty) {
      //     return [];
      //   }
      //   return coursesJson.map((json) => CourseModel.fromJson(json)).toList();
      // } else {
      //   throw ApiException(response.statusCode!, response.data.toString());
      // }
    } on DioException catch (e) {
      log('DioException in AcademicRemoteDataSource.getCoursesByMajorId: $e');
      rethrow;
    } catch (e) {
      log('Error in AcademicRemoteDataSource.getCoursesByMajorId: $e');
      throw Exception('Failed to fetch courses by major ID: $e');
    }
  }

  // دالة مساعدة لإنشاء بيانات وهمية للمقررات
  List<CourseModel> _getMockCourses(String majorId) {
    // قائمة المواد وأسماء الدكاترة من البيانات الحقيقية
    final List<Map<String, dynamic>> coursesData = [
      {'id': '1', 'title': 'التعلم الإلكتروني', 'doctor': 'د/باسل حافظ'},
      {'id': '2', 'title': 'الوسائط المتعددة', 'doctor': 'د/أسامة فاروق'},
      {'id': '3', 'title': 'نظم المعلومات الجغرافية', 'doctor': 'د/بن بيلا'},
      {'id': '4', 'title': 'الشبكات العصبية', 'doctor': 'د/محمد أحمد'},
      {'id': '5', 'title': 'أمن المعلومات', 'doctor': 'د/سارة محمود'},
      {'id': '6', 'title': 'قواعد البيانات', 'doctor': 'د/أحمد علي'},
      {'id': '7', 'title': 'الذكاء الاصطناعي', 'doctor': 'د/فاطمة حسن'},
      {'id': '8', 'title': 'هندسة البرمجيات', 'doctor': 'د/عمر خالد'},
      {'id': '9', 'title': 'الحوسبة السحابية', 'doctor': 'د/نور الدين'},
      {'id': '10', 'title': 'إنترنت الأشياء', 'doctor': 'د/ليلى عبدالله'},
    ];

    return coursesData.map((courseData) {
      return CourseModel(
        id: courseData['id'],
        title: courseData['title'],
        doctorName: courseData['doctor'],
        majorId: majorId,
        levelId: '1', // قيمة افتراضية
        subMajorId: null,
        // الأعداد ستُحسب لاحقاً في الـ controller
        examsCount: 0,
        pdfsCount: 0,
        booksCount: 0,
        videosCount: 0,
      );
    }).toList();
  }
}
