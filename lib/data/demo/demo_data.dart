/// Sample data for the public web demo.
///
/// Everything here is invented for the demo: there are no real students, marks
/// or university numbers. The shapes match the real API responses so the app
/// parses them through the same models it uses in production. See `DemoMode`.
class DemoData {
  DemoData._();

  /// Response of `POST auth/login-user`, accepted by `AuthRepositoryImpl`.
  static Map<String, dynamic> loginResponse() => {
        'message': 'Login successful (demo data)',
        'token': 'demo-token',
      };

  /// Response list of `GET /major`.
  static List<Map<String, dynamic>> majors() => [
        {'id': 'demo-cs', 'title': 'علوم الحاسب'},
        {'id': 'demo-is', 'title': 'نظم المعلومات'},
        {'id': 'demo-ai', 'title': 'الذكاء الاصطناعي'},
        {'id': 'demo-se', 'title': 'هندسة البرمجيات'},
        {'id': 'demo-bio', 'title': 'المعلوماتية الحيوية'},
        {'id': 'demo-it', 'title': 'تكنولوجيا المعلومات'},
      ];

  /// Items of `GET /lecture-time`. Times use the "h:mm a - h:mm a" format the
  /// schedule screen parses.
  static List<Map<String, dynamic>> lectureTimes() => [
        {
          'id': 'demo-lecture-1',
          'courseName': 'التعلم الإلكتروني',
          'DoctorName': 'د/باسل حافظ',
          'rangeTime': '9:00 AM - 11:00 AM',
        },
        {
          'id': 'demo-lecture-2',
          'courseName': 'الوسائط المتعددة',
          'DoctorName': 'د/أسامة فاروق',
          'rangeTime': '11:00 AM - 1:00 PM',
        },
        {
          'id': 'demo-lecture-3',
          'courseName': 'قواعد البيانات',
          'DoctorName': 'د/أحمد علي',
          'rangeTime': '1:00 PM - 3:00 PM',
        },
        {
          'id': 'demo-lecture-4',
          'courseName': 'الذكاء الاصطناعي',
          'DoctorName': 'د/فاطمة حسن',
          'rangeTime': '3:00 PM - 5:00 PM',
        },
        {
          'id': 'demo-lecture-5',
          'courseName': 'أمن المعلومات',
          'DoctorName': 'د/سارة محمود',
          'rangeTime': '5:00 PM - 7:00 PM',
        },
      ];

  /// Response of `GET /user/profile`.
  static Map<String, dynamic> studentProfile() => {
        'userData': {
          'id': 'demo-0001',
          'name': 'طالب تجريبي',
          'email': 'demo@student.example',
          'gender': 'male',
          'collage': 'كلية الحاسبات والمعلومات',
          'university': 'جامعة قناة السويس',
          'level': '4',
          'major': 'علوم الحاسب',
          'GPA': '3.40',
        },
      };

  /// Response of `GET /user/admin/profile`.
  static Map<String, dynamic> teacherProfile() => {
        'userData': {
          'id': 'demo-admin-0001',
          'name': 'مدرس تجريبي',
          'email': 'doctor@demo.example',
          'gender': 'female',
        },
      };
}
