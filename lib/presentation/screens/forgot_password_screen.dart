import 'package:fci_app_new/app_pages/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class ForgotPasswordScreen extends StatelessWidget {
  ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF001a4f), // نفس خلفية login_screen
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
                const SizedBox(height: 80),
                _buildSorryMessage(),
                const SizedBox(height: 20),
                _buildInstructionMessage(),
                const SizedBox(height: 40),
                _buildBackButton(),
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

  Widget _buildSorryMessage() {
    return Text(
      'sorry'.tr,
      textAlign: TextAlign.center,
      style: GoogleFonts.cairo(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
    );
  }

  Widget _buildInstructionMessage() {
    return Text(
      'برجاء الرجوع الي شؤون الطلاب',
      textAlign: TextAlign.center,
      style: GoogleFonts.cairo(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: Colors.white70,
      ),
    );
  }

  Widget _buildBackButton() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: OutlinedButton.icon(
        onPressed: () {
          Get.back(); // العودة للصفحة السابقة
        },
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          side: BorderSide(
            color: Colors.white.withOpacity(0.5),
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: Icon(
          Icons.arrow_back_ios,
          color: Colors.white70,
          size: 18,
        ),
        label: Text(
          'العودة',
          style: GoogleFonts.cairo(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.white70,
          ),
        ),
      ),
    );
  }
}
