// lib/main_pdf_test.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'test_pdf_viewer.dart';

void main() {
  runApp(PdfTestApp());
}

class PdfTestApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'اختبار مشغل PDF المحسن',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Cairo',
        useMaterial3: true,
      ),
      home: const TestPdfViewerScreen(),
    );
  }
}
