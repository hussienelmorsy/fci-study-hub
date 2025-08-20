// lib/simple_video_test.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'presentation/widgets/video_player_screen.dart';

class SimpleVideoTestScreen extends StatelessWidget {
  const SimpleVideoTestScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // فيديوهات اختبار بأسماء بسيطة
    final List<Map<String, String>> simpleTestVideos = [
      // فيديوهات من الإنترنت (مضمونة العمل)
      {
        'title': '🌐 فيديو إنترنت 1 - Big Buck Bunny (10s)',
        'url':
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
        'type': 'network',
        'description': 'فيديو قصير للاختبار السريع'
      },
      {
        'title': '🌐 فيديو إنترنت 2 - Elephant Dream',
        'url':
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
        'type': 'network',
        'description': 'فيديو متوسط الطول'
      },
      {
        'title': '🌐 فيديو إنترنت 3 - For Bigger Blazes',
        'url':
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
        'type': 'network',
        'description': 'فيديو عالي الجودة'
      },

      // فيديوهات محلية بأسماء آمنة ومحدثة
      {
        'title': '📁 فيديو محلي 1 - فوائد التعلم الإلكتروني',
        'url': 'assets/dummy/video/elearning_benefits.mp4',
        'type': 'asset',
        'description': 'اختبار الملف المحلي الأول (اسم آمن)'
      },
      {
        'title': '📁 فيديو محلي 2 - التعلم الإلكتروني والتعليم',
        'url': 'assets/dummy/video/elearning_education_tedx.mp4',
        'type': 'asset',
        'description': 'اختبار الملف المحلي الثاني (اسم آمن)'
      },
      {
        'title': '📁 فيديو محلي 3 - عينة من يوتيوب',
        'url': 'assets/dummy/video/youtube_sample_video.mp4',
        'type': 'asset',
        'description': 'اختبار الملف المحلي الثالث (اسم آمن)'
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('اختبار مشغل الفيديو البسيط'),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // رسالة تعليمات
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
                  '📋 تعليمات الاختبار:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '• جرب الفيديوهات من الإنترنت أولاً (🌐)\n'
                  '• إذا عملت، فالمشكلة في الملفات المحلية\n'
                  '• إذا لم تعمل، فالمشكلة في مشغل الفيديو نفسه\n'
                  '• راقب رسائل الخطأ في Debug Console\n'
                  '• جرب الميزات الجديدة:\n'
                  '  - زر التشغيل/الإيقاف المركزي الكبير\n'
                  '  - أزرار التقديم/الإرجاع (±10s)\n'
                  '  - تبديل الاتجاه (رأسي/أفقي)\n'
                  '• اضغط على الفيديو لإظهار/إخفاء أدوات التحكم',
                  style: TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),

          // قائمة الفيديوهات
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: simpleTestVideos.length,
              itemBuilder: (context, index) {
                final video = simpleTestVideos[index];
                final isNetwork = video['type'] == 'network';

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
                      video['title']!,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          video['description']!,
                          style: const TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isNetwork ? '🌐 من الإنترنت' : '📁 ملف محلي',
                          style: TextStyle(
                            fontSize: 11,
                            color: isNetwork ? Colors.green : Colors.orange,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    trailing:
                        const Icon(Icons.play_circle_fill, color: Colors.blue),
                    onTap: () {
                      // عرض dialog تأكيد للملفات المحلية
                      if (!isNetwork) {
                        _showAssetVideoWarning(context, video);
                      } else {
                        _playVideo(video['url']!);
                      }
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

  void _showAssetVideoWarning(BuildContext context, Map<String, String> video) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ تحذير'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('هذا ملف محلي قد يحتوي على رموز خاصة في اسمه.'),
            const SizedBox(height: 8),
            Text('المسار: ${video['url']}'),
            const SizedBox(height: 8),
            const Text('إذا فشل التشغيل، تحقق من:'),
            const Text('• وجود الملف في المجلد'),
            const Text('• عدم وجود رموز خاصة في اسم الملف'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _playVideo(video['url']!);
            },
            child: const Text('تشغيل'),
          ),
        ],
      ),
    );
  }

  void _playVideo(String url) {
    Get.to(() => VideoPlayerScreen(videoUrl: url));
  }
}
