// lib/main_debug_pdf.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'debug_pdf_test.dart';

void main() {
  runApp(DebugPdfApp());
}

class DebugPdfApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Debug PDF Assets',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.red,
        useMaterial3: true,
      ),
      home: const DebugPdfTestScreen(),
    );
  }
}
