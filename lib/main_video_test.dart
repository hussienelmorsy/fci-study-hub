// lib/main_video_test.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'simple_video_test.dart';

void main() {
  runApp(VideoTestApp());
}

class VideoTestApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'اختبار مشغل الفيديو',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Cairo',
        useMaterial3: true,
      ),
      home: const SimpleVideoTestScreen(),
    );
  }
}
