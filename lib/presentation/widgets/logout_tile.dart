// lib\presentation\widgets\logout_tile.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
// تم حذف: import 'package:fci_app_new/data/services/auth_service.dart'; // لم يعد هذا الملف موجودًا
import 'package:fci_app_new/app_pages/app_routes.dart'; //
import 'package:fci_app_new/presentation/controllers/auth_controller.dart'; // استيراد AuthController

class LogoutTile extends StatelessWidget {
  const LogoutTile({super.key});

  Future<void> _showLogoutDialog(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('logout'.tr),
        content: Text('logout_confirmation'.tr),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('cancel'.tr),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text('logout'.tr),
          ),
        ],
      ),
    );

    if (result == true) {
      // البحث عن AuthController لتشغيل عملية تسجيل الخروج
      final authController = Get.find<
          AuthController>(); // استخدام AuthController بدلاً من AuthService
      await authController.logout(); // استدعاء دالة logout() من AuthController
      Get.offAllNamed(
          AppRoutes.roleSelection); // بعد الخروج، العودة إلى شاشة اختيار الدور
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text('logout'.tr),
      leading: const Icon(Icons.exit_to_app),
      onTap: () => _showLogoutDialog(context), // عند الضغط على "تسجيل الخروج"
    );
  }
}
