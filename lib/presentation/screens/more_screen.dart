// lib/features/settings/presentation/screens/more_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app_pages/app_routes.dart';
import '../widgets/dark_mode_setting_tile.dart';
import '../widgets/language_setting_tile.dart';
import '../widgets/logout_tile.dart';
import '../widgets/notifications_setting_tile.dart';
import '../widgets/settings_section_header.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('more'.tr), // "المزيد
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_forward,
            color: Theme.of(context).iconTheme.color,
          ),
          onPressed: () =>
              Get.toNamed(AppRoutes.homeScreen), // Navigate to the home screen
        ),
      ),
      body: const SettingsList(),
      extendBody: true,
    );
  }
}

class SettingsList extends StatelessWidget {
  const SettingsList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SettingsSectionHeader(
            title: 'general_settings'.tr), // "الإعدادات العامة
        DarkModeSettingTile(),
        NotificationsSettingTile(),
        LanguageSettingTile(),
        SettingsSectionDivider(),
        SettingsSectionHeader(title: 'account'.tr), // "الحساب
        LogoutTile(),
      ],
    );
  }
}
