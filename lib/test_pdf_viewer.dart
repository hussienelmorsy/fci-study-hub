// lib/test_pdf_viewer.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'data/models/material_item_model.dart';
import 'presentation/screens/pdf_viewer_screen.dart';

class TestPdfViewerScreen extends StatelessWidget {
  const TestPdfViewerScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> testPdfs = [
      // PDF files from assets (using actual existing files)
      {
        'title': '📄 ملف PDF محلي 1 - أسئلة التعلم الإلكتروني',
        'url': 'assets/dummy/pdf/E-learning_ch1_Q.pdf',
        'type': 'asset',
        'description': 'أسئلة الفصل الأول للتعلم الإلكتروني',
        'category': 'محلي'
      },
      {
        'title': '📄 ملف PDF محلي 2 - أسئلة وأجوبة التعلم الإلكتروني',
        'url': 'assets/dummy/pdf/E-Learning_QA_ch1.pdf',
        'type': 'asset',
        'description': 'أسئلة وأجوبة الفصل الأول',
        'category': 'محلي'
      },
      {
        'title': '📄 ملف PDF محلي 3 - بنك أسئلة التعلم الإلكتروني',
        'url': 'assets/dummy/pdf/Testbank E-Learning.pdf',
        'type': 'asset',
        'description': 'بنك أسئلة شامل للتعلم الإلكتروني',
        'category': 'محلي'
      },

      // PDF files from network
      {
        'title': '🌐 ملف PDF من الإنترنت 1 - عينة',
        'url':
            'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
        'type': 'network',
        'description': 'ملف PDF تجريبي من الإنترنت',
        'category': 'شبكة'
      },
      {
        'title': '🌐 ملف PDF من الإنترنت 2 - دليل Flutter',
        'url': 'https://flutter.dev/assets/flutter-logo-sharing.png',
        'type': 'network',
        'description': 'ملف تجريبي آخر من الإنترنت',
        'category': 'شبكة'
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('اختبار مشغل PDF المحسن'),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Instructions panel
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '🎯 الميزات الجديدة في مشغل PDF:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '• 🔍 البحث في النص مع تمييز النتائج (محدث)\n'
                  '• 🔍 أزرار التكبير والتصغير مع عرض النسبة\n'
                  '• 📄 التنقل المحسن بين الصفحات\n'
                  '• 🌙 الوضع الليلي والنهاري\n'
                  '• 📱 وضع ملء الشاشة (إصلاح الخروج)\n'
                  '• 💾 حفظ آخر صفحة وإعدادات التكبير\n'
                  '• 🔄 تدوير المستند (محدث)\n'
                  '• 📤 مشاركة الملف (إصلاح)\n'
                  '• 🎨 واجهة مستخدم محسنة مع animations\n'
                  '• ✅ إصلاح جميع المشاكل المبلغ عنها',
                  style: TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),

          // PDF list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: testPdfs.length,
              itemBuilder: (context, index) {
                final pdf = testPdfs[index];
                final isNetwork = pdf['type'] == 'network';

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isNetwork ? Colors.green : Colors.orange,
                      child: Icon(
                        isNetwork ? Icons.cloud : Icons.folder,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      pdf['title']!,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pdf['description']!,
                          style: const TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: isNetwork
                                ? Colors.green.withOpacity(0.2)
                                : Colors.orange.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            pdf['category']!,
                            style: TextStyle(
                              fontSize: 10,
                              color: isNetwork
                                  ? Colors.green[700]
                                  : Colors.orange[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    trailing:
                        const Icon(Icons.picture_as_pdf, color: Colors.red),
                    onTap: () {
                      // Create MaterialItemModel for testing
                      final material = MaterialItemModel(
                        id: 'test_${index}',
                        title: pdf['title']!,
                        url: pdf['url']!,
                        type: 'pdfs',
                        description: pdf['description']!,
                        isDownloaded: false,
                        isFavorite: false,
                        lastPage: 1,
                      );

                      Get.to(() => PdfViewerScreen(material: material));
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
