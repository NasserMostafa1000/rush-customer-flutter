import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_constants.dart';
import '../constants/storage_keys.dart';
import '../services/storage_service.dart';

/// Controls app locale and persists the choice.
class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    final saved = ref.read(sharedPreferencesProvider).getString(StorageKeys.locale);
    if (saved != null && AppConstants.supportedLocales.contains(saved)) {
      return Locale(saved);
    }
    return const Locale(AppConstants.defaultLocale);
  }

  void setLocale(Locale locale) {
    if (AppConstants.supportedLocales.contains(locale.languageCode)) {
      state = locale;
      ref
          .read(sharedPreferencesProvider)
          .setString(StorageKeys.locale, locale.languageCode);
    }
  }

  void setLanguageCode(String code) => setLocale(Locale(code));

  void toggleArabicEnglish() {
    setLanguageCode(
      state.languageCode == AppConstants.arabicLocale
          ? AppConstants.englishLocale
          : AppConstants.arabicLocale,
    );
  }
}

final localeProvider =
    NotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);
