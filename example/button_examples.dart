import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// مثال على كيفية استخدام تصميم الأزرار الجديد
class ButtonExamples extends StatelessWidget {
  const ButtonExamples({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF001a4f),
      appBar: AppBar(
        title: Text('أمثلة على الأزرار الجديدة'),
        backgroundColor: Color(0xFF001a4f),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // زر تسجيل الدخول الأساسي
            _buildPrimaryButton(
              text: 'تسجيل الدخول',
              onPressed: () {},
            ),
            
            SizedBox(height: 20),
            
            // زر ثانوي بحدود
            _buildSecondaryButton(
              text: 'هل نسيت كلمة المرور؟',
              onPressed: () {},
            ),
            
            SizedBox(height: 20),
            
            // زر بأيقونة
            _buildIconButton(
              text: 'العودة للخلف',
              icon: Icons.arrow_back_ios,
              onPressed: () {},
            ),
            
            SizedBox(height: 40),
            
            // أمثلة على ألوان مختلفة
            Text(
              'أمثلة على ألوان مختلفة:',
              style: GoogleFonts.cairo(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            SizedBox(height: 20),
            
            // زر أخضر للنجاح
            _buildCustomButton(
              text: 'تم بنجاح',
              colors: [Colors.green.shade400, Colors.green.shade600],
              onPressed: () {},
            ),
            
            SizedBox(height: 15),
            
            // زر أحمر للخطر
            _buildCustomButton(
              text: 'حذف',
              colors: [Colors.red.shade400, Colors.red.shade600],
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }

  /// زر أساسي بتدرج أزرق
  Widget _buildPrimaryButton({
    required String text,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: double.infinity,
      height: 56,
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
            color: Color(0xFF0C8CE9).withOpacity(0.3),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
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

  /// زر ثانوي بحدود شفافة
  Widget _buildSecondaryButton({
    required String text,
    required VoidCallback onPressed,
  }) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: Colors.white.withOpacity(0.3),
            width: 1,
          ),
        ),
      ),
      child: Text(
        text,
        style: GoogleFonts.cairo(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Colors.white70,
        ),
      ),
    );
  }

  /// زر بأيقونة وحدود
  Widget _buildIconButton({
    required String text,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton.icon(
      onPressed: onPressed,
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
        icon,
        color: Colors.white70,
        size: 18,
      ),
      label: Text(
        text,
        style: GoogleFonts.cairo(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Colors.white70,
        ),
      ),
    );
  }

  /// زر مخصص بألوان قابلة للتخصيص
  Widget _buildCustomButton({
    required String text,
    required List<Color> colors,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: colors.first.withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          text,
          style: GoogleFonts.cairo(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
