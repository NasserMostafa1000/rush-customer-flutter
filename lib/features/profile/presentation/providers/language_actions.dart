import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import 'profile_providers.dart';

/// Updates local UI locale and, when signed in, persists `preferred_language`
/// on the backend (`PATCH /auth/language`).
Future<void> changeAppLanguage(WidgetRef ref, String languageCode) async {
  ref.read(localeProvider.notifier).setLanguageCode(languageCode);

  final current = ref.read(currentUserProvider);
  if (current == null) return;

  try {
    await ref.read(profileActionsProvider).updateLanguage(languageCode);
    // Server now returns notifications in the new language.
    ref.invalidate(notificationsProvider);
  } on Object {
    // Locale already changed locally; backend sync is best-effort.
  }
}
