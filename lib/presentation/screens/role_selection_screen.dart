// lib/presentation/screens/role_selection_screen.dart
import 'package:fci_app_new/styles/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fci_app_new/app_pages/app_routes.dart'; //

import 'package:google_fonts/google_fonts.dart'; //

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF001a4f), //
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                const SizedBox(height: 50),
                _buildLogo(),
                const SizedBox(height: 20),
                _buildTitle(),
                const SizedBox(height: 40),
                _buildSubtitle(),
                const SizedBox(height: 80),
                _buildRoleButton(
                  context,
                  text: 'student_role'.tr,
                  role: 'user',
                  icon: Icons.school,
                  onPressed: () {
                    Get.toNamed(AppRoutes.login, arguments: 'user');
                  },
                ),
                const SizedBox(height: 20),
                _buildRoleButton(
                  context,
                  text: 'teacher_role'.tr,
                  role: 'admin',
                  icon: Icons.person,
                  onPressed: () {
                    Get.toNamed(AppRoutes.login, arguments: 'admin');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Image.asset(
      'assets/icons/logo_icon.png',
      height: 200,
      width: 200,
    );
  }

  Widget _buildTitle() {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        children: [
          TextSpan(
            text: 'Fci',
            style: GoogleFonts.cairo(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          TextSpan(
            text: 'Hub',
            style: GoogleFonts.cairo(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0C8CE9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtitle() {
    return Text(
      'اختر دورك لتسجيل الدخول'.tr,
      style: AppTextStyles.bodyText.copyWith(color: Colors.white),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildRoleButton(BuildContext context,
      {required String text,
      required String role,
      required IconData icon,
      required VoidCallback onPressed}) {
    return Container(
      width: double.infinity,
      height: 56,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF0C8CE9),
            Color(0xFF1E88E5),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF0C8CE9).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        icon: Icon(
          icon,
          color: Colors.white,
          size: 24,
        ),
        label: Text(
          text,
          style: GoogleFonts.cairo(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
