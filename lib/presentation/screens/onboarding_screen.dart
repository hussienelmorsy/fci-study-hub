import 'package:fci_app_new/app_pages/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../styles/styles.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  static const String id = "/onboarding";

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final controller = PageController();
  bool isLastPage = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFf001a4f),
      body: Container(
        padding: const EdgeInsets.only(bottom: 80),
        child: PageView(
          controller: controller,
          onPageChanged: (index) {
            setState(() => isLastPage = index == 4);
          },
          children: [
            _buildPage(
              'assets/images/onboarding_screen/Group_136.svg',
              "welcome_to_fci".tr, // "Welcome to FCI App",
            ),
            _buildPage(
              'assets/images/onboarding_screen/Group_364.svg',
              "integrated_platform"
                  .tr, // We offer you an integrated educational platform
            ),
            _buildPage(
              'assets/images/onboarding_screen/amico.svg',
              "browse_news".tr, // Browse all the faculty news
            ),
            _buildPage(
              'assets/images/onboarding_screen/cuate.svg',
              "check_schedule"
                  .tr, // Check your daily lessons and weekly schedule
            ),
            _buildPage(
              'assets/images/onboarding_screen/rafiki.svg',
              "confirm_attendance".tr, // Confirm your attendance
            ),
          ],
        ),
      ),
      bottomSheet:
          isLastPage ? _buildGetStartedButton() : _buildNavigationControls(),
    );
  }

  Widget _buildPage(String image, String text) {
    return Container(
      // color: color,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              image,
              height: 300,
              width: 300,
            ),
            const SizedBox(height: 20),
            Stack(
              children: [
                Center(
                  child: Text(
                    text,
                    style: AppTextStyles.headline1,
                    textAlign: TextAlign.center,
                  ),
                ),
                Center(
                  child: Text(
                    text,
                    style: AppTextStyles.headline1Fill,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGetStartedButton() {
    return TextButton(
      style: TextButton.styleFrom(
        minimumSize: const Size.fromHeight(80),
      ),
      onPressed: () async {
        // Navigate to the home screen
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(
            "onboarding_completed", true); // Set onboarding completed
        Get.offNamed(AppRoutes.roleSelection); // Navigate to HomeScreen
      },
      child: Text(
        "get_started".tr, //Get Started
        style: AppTextStyles.bodyText,
      ),
    );
  }

  Widget _buildNavigationControls() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      height: 80,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton(
            onPressed: () => controller.jumpToPage(4),
            child: Text(
              'skip'.tr,
              style: AppTextStyles.bodyText,
            ), // Skip
          ),
          SmoothPageIndicator(
            controller: controller,
            count: 5,
            effect: const JumpingDotEffect(
              dotColor: Color(0xFF0C8CE9),
              activeDotColor: Color(0xFF0C8CE9),
              spacing: 16.0,
            ),
          ),
          TextButton(
            onPressed: () {
              controller.nextPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            },
            child: Text(
              'next'.tr,
              style: AppTextStyles.bodyText,
            ), // Next
          ),
        ],
      ),
    );
  }
}
