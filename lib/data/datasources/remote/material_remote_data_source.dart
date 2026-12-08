// lib/data/datasources/remote/material_remote_data_source.dart
import 'dart:developer';
import 'package:dio/dio.dart'; //
import 'package:fci_app_new/data/api/api_service.dart'; //
import 'package:fci_app_new/data/models/material_item_model.dart'; //

class MaterialRemoteDataSource {
  final ApiService _apiService; //

  MaterialRemoteDataSource(this._apiService);

  Future<List<MaterialItemModel>> getMaterialsByCourseAndType(
      String courseId, String materialType) async {
    log('MaterialRemoteDataSource: Attempting to fetch $materialType for course $courseId');
    try {
      // ** هنا سيتم دمج استدعاء API حقيقي لاحقاً **
      // final response = await _apiService.get('/materials', queryParameters: {'courseId': courseId, 'type': materialType});
      // if (response.statusCode == 200) {
      //   final List<dynamic> materialsJson = response.data['data'] ?? [];
      //   return materialsJson.map((json) => MaterialItemModel.fromJson(json)).toList();
      // } else {
      //   throw ApiException(response.statusCode!, response.data.toString());
      // }

      // ** في الوقت الحالي: بيانات وهمية تُشير إلى مسارات Assets محلية **
      await Future.delayed(
          const Duration(milliseconds: 500)); // محاكاة لتاخير الشبكة

      return _getMockMaterials(
          courseId, materialType); // دالة مساعدة لإنشاء بيانات وهمية
    } on DioException catch (e) {
      log('DioException in MaterialRemoteDataSource.getMaterialsByCourseAndType: $e');
      rethrow;
    } catch (e) {
      log('Error in MaterialRemoteDataSource.getMaterialsByCourseAndType: $e');
      throw Exception('Failed to fetch materials: $e');
    }
  }

  // دالة مساعدة لتوليد بيانات وهمية (تستخدم مسارات Assets وتجعل العناوين ومسارات الملفات فريدة)
  List<MaterialItemModel> _getMockMaterials(
      String courseId, String materialType) {
    List<MaterialItemModel> mockData = [];

    // **هذه هي القوائم التي تم تحديثها بأسماء الملفات الفعلية من مجلد الـ Assets**
    const List<String> pdfAssetPaths = [
      'assets/dummy/pdf/E-learning_ch1_Q.pdf',
      'assets/dummy/pdf/E-Learning_QA_ch1.pdf',
      'assets/dummy/pdf/Testbank E-Learning.pdf',
    ];
    const List<String> videoAssetPaths = [
      'assets/dummy/video/elearning_benefits.mp4',
      'assets/dummy/video/elearning_education_tedx.mp4',
      'assets/dummy/video/youtube_sample_video.mp4',
    ];
    const List<String> bookAssetPaths = [
      'assets/dummy/book/dummy_book_1.pdf', // بناءً على الصورة، هذه الأسماء عامة
      'assets/dummy/book/dummy_book_2.pdf', // بناءً على الصورة، هذه الأسماء عامة
    ];
    const List<String> examAssetPaths = [
      'assets/dummy/exam/dummy_exam_1.pdf', // بناءً على الصورة، هذه الأسماء عامة
      'assets/dummy/exam/dummy_exam_2.pdf', // بناءً على الصورة، هذه الأسماء عامة
    ];
    const String defaultThumbnail = 'assets/dummy/video/dummy_thumbnail.png'; //
    // Sample thumbnails bundled with the demo, one per course subject.
    const Map<String, String> courseThumbnails = {
      '1': 'assets/dummy/video/thumb_elearning.png',
      '2': 'assets/dummy/video/thumb_multimedia.png',
      '3': 'assets/dummy/video/thumb_gis.png',
      '4': 'assets/dummy/video/thumb_neural.png',
      '5': 'assets/dummy/video/thumb_security.png',
      '6': 'assets/dummy/video/thumb_databases.png',
      '7': 'assets/dummy/video/thumb_ai.png',
      '8': 'assets/dummy/video/thumb_software.png',
      '9': 'assets/dummy/video/thumb_cloud.png',
      '10': 'assets/dummy/video/thumb_iot.png',
    };

    // قائمة المواد وأسماء الدكاترة من البيانات الحقيقية
    final Map<String, Map<String, dynamic>> courseData = {
      '1': {'title': 'التعلم الإلكتروني', 'doctor': 'د/باسل حافظ'},
      '2': {'title': 'الوسائط المتعددة', 'doctor': 'د/أسامة فاروق'},
      '3': {'title': 'نظم المعلومات الجغرافية', 'doctor': 'د/بن بيلا'},
      '4': {'title': 'الشبكات العصبية', 'doctor': 'د/محمد أحمد'},
      '5': {'title': 'أمن المعلومات', 'doctor': 'د/سارة محمود'},
      '6': {'title': 'قواعد البيانات', 'doctor': 'د/أحمد علي'},
      '7': {'title': 'الذكاء الاصطناعي', 'doctor': 'د/فاطمة حسن'},
      '8': {'title': 'هندسة البرمجيات', 'doctor': 'د/عمر خالد'},
      '9': {'title': 'الحوسبة السحابية', 'doctor': 'د/نور الدين'},
      '10': {'title': 'إنترنت الأشياء', 'doctor': 'د/ليلى عبدالله'},
    };

    String baseTitle = '';
    List<String> currentAssetPaths = [];
    String baseCourseTitle =
        courseData[courseId]?['title'] ?? 'مادة غير معروفة';
    String baseDoctorName = courseData[courseId]?['doctor'] ?? 'د/غير محدد';

    if (materialType == 'pdfs') {
      baseTitle = 'مذكرة';
      currentAssetPaths = pdfAssetPaths;
    } else if (materialType == 'videos') {
      baseTitle = 'فيديو محاضرة';
      currentAssetPaths = videoAssetPaths;
    } else if (materialType == 'books') {
      baseTitle = 'كتاب مرجعي';
      currentAssetPaths = bookAssetPaths;
    } else if (materialType == 'exams') {
      baseTitle = 'امتحان سابق';
      currentAssetPaths = examAssetPaths;
    }

    // تحديد عدد المحتويات بناءً على المادة ونوع المحتوى لإضافة تنوع
    final Map<String, Map<String, int>> materialCounts = {
      '1': {
        'pdfs': 8,
        'videos': 12,
        'books': 3,
        'exams': 5
      }, // التعلم الإلكتروني
      '2': {
        'pdfs': 6,
        'videos': 15,
        'books': 4,
        'exams': 3
      }, // الوسائط المتعددة
      '3': {
        'pdfs': 10,
        'videos': 8,
        'books': 2,
        'exams': 6
      }, // نظم المعلومات الجغرافية
      '4': {'pdfs': 7, 'videos': 10, 'books': 5, 'exams': 4}, // الشبكات العصبية
      '5': {'pdfs': 12, 'videos': 6, 'books': 3, 'exams': 8}, // أمن المعلومات
      '6': {'pdfs': 9, 'videos': 11, 'books': 4, 'exams': 7}, // قواعد البيانات
      '7': {
        'pdfs': 11,
        'videos': 14,
        'books': 6,
        'exams': 5
      }, // الذكاء الاصطناعي
      '8': {'pdfs': 8, 'videos': 9, 'books': 3, 'exams': 6}, // هندسة البرمجيات
      '9': {
        'pdfs': 5,
        'videos': 13,
        'books': 2,
        'exams': 4
      }, // الحوسبة السحابية
      '10': {'pdfs': 7, 'videos': 16, 'books': 4, 'exams': 3}, // إنترنت الأشياء
    };

    int itemCount = materialCounts[courseId]?[materialType] ?? 5;

    // إنشاء عناصر بناءً على العدد المحدد لكل مادة ونوع
    for (int i = 0; i < itemCount; i++) {
      String uniqueTitle =
          '$baseTitle ${i + 1} - $baseCourseTitle ($materialType)';
      String assetUrl = currentAssetPaths.isNotEmpty
          ? currentAssetPaths[i % currentAssetPaths.length]
          : '';
      String? thumbnail = (materialType == 'videos' && assetUrl.isNotEmpty)
          ? (courseThumbnails[courseId] ?? defaultThumbnail)
          : null;

      mockData.add(MaterialItemModel(
        id: '$courseId-$materialType-${i + 1}',
        title: uniqueTitle,
        url: assetUrl,
        type: materialType,
        doctorName: baseDoctorName,
        courseTitle: baseCourseTitle,
        thumbnailUrl: thumbnail,
        isDownloaded: i % 2 == 0,
        isFavorite: i % 3 == 0,
        canEdit: true, // صلاحيات وهمية للمدرسين
        canDelete: true, // صلاحيات وهمية للمدرسين
      ));
    }
    return mockData;
  }
}
