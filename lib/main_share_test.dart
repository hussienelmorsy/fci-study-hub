// lib/main_share_test.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'test_share_fix.dart';

void main() {
  runApp(ShareTestApp());
}

class ShareTestApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'PDF Share Fix Test',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        fontFamily: 'Cairo',
        useMaterial3: true,
      ),
      home: const TestShareFixScreen(),
    );
  }
}
