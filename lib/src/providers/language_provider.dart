// lib/src/providers/language_provider.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage { english, kiswahili }

extension AppLanguageExtension on AppLanguage {
  String get code {
    switch (this) {
      case AppLanguage.english:
        return 'en';
      case AppLanguage.kiswahili:
        return 'sw';
    }
  }

  String get name {
    switch (this) {
      case AppLanguage.english:
        return 'English';
      case AppLanguage.kiswahili:
        return 'Kiswahili';
    }
  }

  Locale get locale {
    return Locale(code);
  }

  static AppLanguage fromCode(String code) {
    switch (code) {
      case 'sw':
        return AppLanguage.kiswahili;
      case 'en':
      default:
        return AppLanguage.english;
    }
  }
}

class LanguageNotifier extends StateNotifier<AppLanguage> {
  LanguageNotifier() : super(AppLanguage.english) {
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString('selected_language') ?? 'en';
    state = AppLanguageExtension.fromCode(languageCode);
  }

  Future<void> setLanguage(AppLanguage language) async {
    state = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_language', language.code);
  }
}

final languageProvider = StateNotifierProvider<LanguageNotifier, AppLanguage>((
  ref,
) {
  return LanguageNotifier();
});
