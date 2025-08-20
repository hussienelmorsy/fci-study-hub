// lib/test_video_player.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'presentation/widgets/video_player_screen.dart';

class TestVideoPlayerScreen extends StatelessWidget {
  const TestVideoPlayerScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> testVideos = [
      // فيديوهات من الإنترنت للاختبار (تعمل بشكل مضمون)
      {
        'title': 'فيديو اختبار 1 - Big Buck Bunny',
        'url':
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
        'type': 'network'
      },
      {
        'title': 'فيديو اختبار 2 - Elephant Dream',
        'url':
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
        'type': 'network'
      },
      {
        'title': 'فيديو اختبار 3 - For Bigger Blazes',
        'url':
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
        'type': 'network'
      },
      // فيديوهات محلية (أسماء محدثة وآمنة)
      {
        'title': 'فيديو محلي 1 - فوائد التعلم الإلكتروني',
        'url': 'assets/dummy/video/elearning_benefits.mp4',
        'type': 'asset'
      },
      {
        'title': 'فيديو محلي 2 - التعلم الإلكتروني والتعليم',
        'url': 'assets/dummy/video/elearning_education_tedx.mp4',
        'type': 'asset'
      },
      {
        'title': 'فيديو محلي 3 - عينة من يوتيوب',
        'url': 'assets/dummy/video/youtube_sample_video.mp4',
        'type': 'asset'
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('اختبار مشغل الفيديو'),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: testVideos.length,
        itemBuilder: (context, index) {
          final video = testVideos[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor:
                    video['type'] == 'asset' ? Colors.blue : Colors.green,
                child: Icon(
                  video['type'] == 'asset' ? Icons.folder : Icons.cloud,
                  color: Colors.white,
                ),
              ),
              title: Text(
                video['title']!,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                video['type'] == 'asset' ? 'ملف محلي' : 'من الإنترنت',
                style: TextStyle(
                  color: video['type'] == 'asset' ? Colors.blue : Colors.green,
                ),
              ),
              trailing: const Icon(Icons.play_arrow),
              onTap: () {
                Get.to(() => VideoPlayerScreen(videoUrl: video['url']!));
              },
            ),
          );
        },
      ),
    );
  }
}
