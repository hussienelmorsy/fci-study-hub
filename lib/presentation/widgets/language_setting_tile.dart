// lib/presentation/widgets/language_setting_tile.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../data/providers/settings_provider.dart';

class LanguageSettingTile extends StatelessWidget {
  const LanguageSettingTile({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    
    return ListTile(
      leading: const Icon(Icons.language),
      title: Text('language'.tr),
      subtitle: Text(
        settingsProvider.settings?.locale.languageCode == 'ar' 
          ? 'arabic'.tr 
          : 'english'.tr
      ),
      trailing: const Icon(Icons.arrow_forward_ios),
      onTap: () => _showLanguageDialog(context, settingsProvider),
    );
  }

  void _showLanguageDialog(BuildContext context, SettingsProvider settingsProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('language'.tr),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<String>(
                title: Text('arabic'.tr),
                value: 'ar',
                groupValue: settingsProvider.settings?.locale.languageCode,
                onChanged: (String? value) {
                  if (value != null) {
                    settingsProvider.changeLanguage(const Locale('ar', 'SA'));
                    Get.updateLocale(const Locale('ar', 'SA'));
                    Navigator.of(context).pop();
                  }
                },
              ),
              RadioListTile<String>(
                title: Text('english'.tr),
                value: 'en',
                groupValue: settingsProvider.settings?.locale.languageCode,
                onChanged: (String? value) {
                  if (value != null) {
                    settingsProvider.changeLanguage(const Locale('en', 'US'));
                    Get.updateLocale(const Locale('en', 'US'));
                    Navigator.of(context).pop();
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('cancel'.tr),
            ),
          ],
        );
      },
    );
  }
}
