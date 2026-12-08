// lib/presentation/screens/login_screen.dart
import 'package:fci_app_new/app_pages/app_routes.dart';
import 'package:fci_app_new/presentation/controllers/login_controller.dart';
import 'package:fci_app_new/presentation/widgets/login_widgets.dart';
import 'package:fci_app_new/styles/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:fci_app_new/core/config/demo_mode.dart';
import 'package:fci_app_new/data/helper/rive_controller.dart';

class LoginScreen extends StatelessWidget {
  // الحصول على المتحكم عبر Get.find() لأنه سيتم تهيئته بواسطة الـ Binding
  final LoginController _controller = Get.find<LoginController>(); //
  // Prefilled in the web demo so a visitor can open the app in one tap.
  final TextEditingController emailController =
      TextEditingController(text: DemoMode.enabled ? DemoMode.email : ''); //
  final TextEditingController passwordController =
      TextEditingController(text: DemoMode.enabled ? DemoMode.password : ''); //
  final FocusNode passwordFocuseNode = FocusNode(); //
  final RxBool isObscureText = true.obs; //
  final riveHelper = RiveAnimationControllerHelper(); //

  LoginScreen({super.key}); //

  @override //
  Widget build(BuildContext context) {
    //
    // استلام الدور المختار من الـ arguments
    final String? role = Get.arguments;
    // يمكنك استخدام 'user' كقيمة افتراضية إذا لم يتم تمرير دور
    final String actualRole = role ?? 'user';

    return Obx(() => ModalProgressHUD(
          //
          inAsyncCall: _controller.isLoading.value, //
          child: Scaffold(
            //
            backgroundColor: Color(0xFF001a4f), //
            body: Form(
              //
              key: _controller.formKey, //
              child: SingleChildScrollView(
                //
                child: Center(
                  //
                  child: Padding(
                    //
                    padding: const EdgeInsets.symmetric(horizontal: 12), //
                    child: Column(
                      //
                      children: [
                        const SizedBox(height: 50), //
                        _buildLogo(), //
                        const SizedBox(height: 20), //
                        _buildTitle(), //
                        const SizedBox(height: 40), //
                        _buildRoleSubTitle(
                            actualRole), // استخدام العنوان الفرعي الجديد بناءً على الدور
                        const SizedBox(height: 80), //
                        // تم الاحتفاظ بهذه الـ Widgets كما هي بناءً على طلبك
                        EmailField(
                          //
                          controller: _controller, //
                          riveHelper: riveHelper, //
                          emailController: emailController, //
                        ),
                        const SizedBox(height: 10), //
                        PasswordField(
                          //
                          controller: _controller, //
                          riveHelper: riveHelper, //
                          isObscureText: isObscureText, //
                          passwordController: passwordController, //
                          passwordFocuseNode: passwordFocuseNode, //
                        ),
                        const SizedBox(height: 20), //
                        _buildLoginButton(actualRole),
                        _buildDemoNote(),
                        const SizedBox(height: 10), //
                        _buildForgotPasswordButton(), //
                        AppGaping.kGap15, //
                        _buildBackToRoleSelectionButton(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ));
  }

  Widget _buildLogo() {
    //
    return Image.asset(
      //
      'assets/icons/logo_icon.png', //
      height: 200, //
      width: 200, //
    );
  }

  Widget _buildTitle() {
    //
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

  // دالة جديدة لإنشاء العنوان الفرعي بناءً على الدور
  Widget _buildRoleSubTitle(String role) {
    String roleKey = (role == 'user') ? 'login_as_student' : 'login_as_teacher';
    return Text(
      roleKey.tr,
      style: AppTextStyles.bodyText.copyWith(color: Colors.white), //
      textAlign: TextAlign.center,
    );
  }

  Widget _buildLoginButton(String role) {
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
            color: Color(0xFF0C8CE9).withOpacity(0.3),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () async {
          // تمرير الدور إلى دالة تسجيل الدخول
          final success = await _controller.login(
            emailController.text,
            passwordController.text,
            role,
          );
          if (success) {
            // التوجيه بعد تسجيل الدخول بنجاح
            Get.offAllNamed(AppRoutes.mainHomeScreen);
          } else {
            // عرض رسالة خطأ
            Get.snackbar(
              'error'.tr,
              'email_invalid'.tr,
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red,
              colorText: Colors.white,
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          'login'.tr, // تسجيل الدخول
          style: GoogleFonts.cairo(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildDemoNote() {
    if (!DemoMode.enabled) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        'نسخة تجريبية للعرض: كل البيانات المعروضة وهمية ومحفوظة داخل التطبيق.',
        textAlign: TextAlign.center,
        style: GoogleFonts.cairo(
          fontSize: 12,
          color: Colors.white70,
        ),
      ),
    );
  }

  Widget _buildForgotPasswordButton() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: TextButton(
        onPressed: () {
          _controller.textColor.value = Color(0xFF0C8CE9);
          _controller.navigateToForgotPassword();
        },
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
          'forgot_password'.tr, // هل نسيت كلمة المرور؟
          style: GoogleFonts.cairo(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.white70,
          ),
        ),
      ),
    );
  }

  Widget _buildBackToRoleSelectionButton() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: OutlinedButton.icon(
        onPressed: () {
          Get.offAllNamed(AppRoutes.roleSelection);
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
          'العودة لاختيار الدور'.tr,
          style: GoogleFonts.cairo(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.white70,
          ),
        ),
      ),
    );
  }

  // تم حذف Widget _buildMicrosoftLoginButton() بشكل كامل
}
