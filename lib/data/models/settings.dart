import 'package:flutter/material.dart';

class Settings {
  final bool isDarkMode;
  final bool areNotificationsEnabled;
  final Locale locale;

  const Settings({
    required this.isDarkMode,
    required this.areNotificationsEnabled,
    required this.locale,
  });

  Settings copyWith({
    bool? isDarkMode,
    bool? areNotificationsEnabled,
    Locale? locale,
  }) {
    return Settings(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      areNotificationsEnabled:
          areNotificationsEnabled ?? this.areNotificationsEnabled,
      locale: locale ?? this.locale,
    );
  }
}
