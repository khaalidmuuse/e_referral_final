// lib/src/l10n/app_localizations.dart
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  Map<String, String> _localizedStrings = {};

  Future<bool> load() async {
    String jsonString;
    try {
      jsonString = await rootBundle.loadString(
        'assets/l10n/${locale.languageCode}.json',
      );
    } catch (e) {
      // Fallback to English if translation file not found
      jsonString = await rootBundle.loadString('assets/l10n/en.json');
    }

    Map<String, dynamic> jsonMap = json.decode(jsonString);
    _localizedStrings = jsonMap.map((key, value) {
      return MapEntry(key, value.toString());
    });

    return true;
  }

  String translate(String key) {
    return _localizedStrings[key] ?? key;
  }

  // Getters for common translations
  String get appName => translate('appName');
  String get login => translate('login');
  String get welcomeBack => translate('welcomeBack');
  String get loginToContinue => translate('loginToContinue');
  String get enterGmailAddress => translate('enterGmailAddress');
  String get enterPassword => translate('enterPassword');
  String get forgotPassword => translate('forgotPassword');
  String get dontHaveAccount => translate('dontHaveAccount');
  String get signUp => translate('signUp');
  String get settings => translate('settings');
  String get language => translate('language');
  String get selectLanguage => translate('selectLanguage');
  String get english => translate('english');
  String get kiswahili => translate('kiswahili');
  String get profileSettings => translate('profileSettings');
  String get fullName => translate('fullName');
  String get email => translate('email');
  String get updateProfile => translate('updateProfile');
  String get changePassword => translate('changePassword');
  String get newPassword => translate('newPassword');
  String get confirmPassword => translate('confirmPassword');
  String get accountActions => translate('accountActions');
  String get viewProfile => translate('viewProfile');
  String get seeCompleteProfile => translate('seeCompleteProfile');
  String get logout => translate('logout');
  String get signOut => translate('signOut');
  String get patients => translate('patients');
  String get facilities => translate('facilities');
  String get referrals => translate('referrals');
  String get healthWorkers => translate('healthWorkers');
  String get status => translate('status');
  String get notifications => translate('notifications');
  String get dashboard => translate('dashboard');
  String get search => translate('search');
  String get filter => translate('filter');
  String get all => translate('all');
  String get active => translate('active');
  String get inactive => translate('inactive');
  String get pending => translate('pending');
  String get accepted => translate('accepted');
  String get rejected => translate('rejected');
  String get completed => translate('completed');
  String get save => translate('save');
  String get cancel => translate('cancel');
  String get delete => translate('delete');
  String get edit => translate('edit');
  String get add => translate('add');
  String get update => translate('update');
  String get close => translate('close');
  String get yes => translate('yes');
  String get no => translate('no');
  String get ok => translate('ok');
  String get error => translate('error');
  String get success => translate('success');
  String get loading => translate('loading');
  String get noDataFound => translate('noDataFound');
  String get tryAgain => translate('tryAgain');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'sw'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    AppLocalizations localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
