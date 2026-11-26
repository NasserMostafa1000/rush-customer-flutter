import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/services/storage_service.dart';

/// Whether the user already finished (or skipped) the intro slides.
class OnboardingController extends Notifier<bool> {
  static const int currentIntroVersion = 4;

  @override
  bool build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final savedVersion = prefs.getInt(StorageKeys.introVersion) ?? 0;
    if (savedVersion < currentIntroVersion) {
      prefs
        ..remove(StorageKeys.onboardingCompleted)
        ..setInt(StorageKeys.introVersion, currentIntroVersion);
      return false;
    }
    return prefs.getBool(StorageKeys.onboardingCompleted) ?? false;
  }

  void complete() {
    ref.read(sharedPreferencesProvider)
      ..setBool(StorageKeys.onboardingCompleted, true)
      ..setInt(StorageKeys.introVersion, currentIntroVersion);
    state = true;
  }
}

final onboardingCompletedProvider =
    NotifierProvider<OnboardingController, bool>(OnboardingController.new);
