import 'package:flutter/material.dart';

import 'app_strings.dart';

/// Supported locales for the app. Add a new one by:
/// 1. Adding its language code here and to `supportedLocales` in main.dart
/// 2. Adding a matching map to `AppStrings`
/// 3. Adding a display name to `AppLocalizations.languageNames`
class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    final result = Localizations.of<AppLocalizations>(context, AppLocalizations);
    assert(result != null, 'AppLocalizations not found in context');
    return result!;
  }

  static const supportedLocales = [Locale('en'), Locale('ar')];

  static const languageNames = {
    'en': 'English',
    'ar': 'العربية',
  };

  Map<String, String> get _table {
    switch (locale.languageCode) {
      case 'ar':
        return AppStrings.ar;
      default:
        return AppStrings.en;
    }
  }

  /// Translate a key, optionally interpolating `{placeholder}` values.
  String tr(String key, [Map<String, String>? params]) {
    var value = _table[key] ?? AppStrings.en[key] ?? key;
    if (params != null) {
      params.forEach((k, v) {
        value = value.replaceAll('{$k}', v);
      });
    }
    return value;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.supportedLocales.any((l) => l.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

/// Shorthand: `context.tr('key')` instead of
/// `AppLocalizations.of(context).tr('key')`.
extension TranslateExtension on BuildContext {
  String tr(String key, [Map<String, String>? params]) => AppLocalizations.of(this).tr(key, params);
}
