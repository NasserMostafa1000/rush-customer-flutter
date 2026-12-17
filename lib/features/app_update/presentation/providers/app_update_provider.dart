import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../data/datasources/app_version_remote_data_source.dart';
import '../../domain/entities/app_version_rules.dart';

class AppUpdateState {
  const AppUpdateState(this.decision, this.rules, this.installed);

  final UpdateDecision decision;
  final AppVersionRules rules;
  final String installed;
}

/// Checked once per app launch. Any failure means "no update needed",
/// so a network problem never locks people out.
final appUpdateProvider = FutureProvider<AppUpdateState>((ref) async {
  final info = await PackageInfo.fromPlatform();
  try {
    final rules = await ref.read(appVersionRemoteProvider).fetch();
    return AppUpdateState(
      decideUpdate(info.version, rules),
      rules,
      info.version,
    );
  } catch (_) {
    return AppUpdateState(
      UpdateDecision.none,
      const AppVersionRules(),
      info.version,
    );
  }
});

/// Set when the user taps "Later" on a suggested update.
final appUpdateDismissedProvider = StateProvider<bool>((ref) => false);
