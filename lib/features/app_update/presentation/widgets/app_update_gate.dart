import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/localization/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/app_version_rules.dart';
import '../providers/app_update_provider.dart';

/// Wraps the whole app. Blocks it when the installed version is below the
/// minimum set in the dashboard; suggests an update when a newer one exists.
class AppUpdateGate extends ConsumerWidget {
  const AppUpdateGate({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appUpdateProvider).valueOrNull;
    final dismissed = ref.watch(appUpdateDismissedProvider);
    if (state == null || state.decision == UpdateDecision.none) return child;

    if (state.decision == UpdateDecision.required) {
      return _ForceUpdateScreen(state: state);
    }
    if (dismissed) return child;
    return Stack(
      children: [
        child,
        Positioned(
          left: 16,
          right: 16,
          bottom: MediaQuery.paddingOf(context).bottom + 16,
          child: _UpdateCard(
            state: state,
            onLater: () =>
                ref.read(appUpdateDismissedProvider.notifier).state = true,
          ),
        ),
      ],
    );
  }
}

String? _storeUrl(AppVersionRules rules) =>
    Platform.isIOS ? rules.iosUrl : rules.androidUrl;

Future<void> _openStore(AppVersionRules rules) async {
  final url = _storeUrl(rules);
  if (url == null) return;
  await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}

class _ForceUpdateScreen extends StatelessWidget {
  const _ForceUpdateScreen({required this.state});

  final AppUpdateState state;

  @override
  Widget build(BuildContext context) {
    final hasUrl = _storeUrl(state.rules) != null;
    return PopScope(
      canPop: false,
      child: Material(
        color: Colors.white,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEFF5E4),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.system_update_rounded,
                    size: 48,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  tr('Update required'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF183A17),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  tr('This version is no longer supported. Please update the app to continue.'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: Color(0xFF5B6157),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${tr('Your version')}: ${state.installed}',
                  style:
                      const TextStyle(fontSize: 13, color: Color(0xFF8A9086)),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: hasUrl ? () => _openStore(state.rules) : null,
                    child: Text(
                      tr('Update now'),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UpdateCard extends StatelessWidget {
  const _UpdateCard({required this.state, required this.onLater});

  final AppUpdateState state;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8,
      shadowColor: const Color(0x33000000),
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.system_update_rounded,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    tr('A new version is available'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF183A17),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 34, end: 8),
              child: Text(
                tr('Update for the latest features and fixes.'),
                style: const TextStyle(fontSize: 13, color: Color(0xFF5B6157)),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: onLater, child: Text(tr('Later'))),
                if (_storeUrl(state.rules) != null)
                  TextButton(
                    onPressed: () => _openStore(state.rules),
                    child: Text(
                      tr('Update'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
