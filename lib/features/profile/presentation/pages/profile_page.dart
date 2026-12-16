import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../addresses/domain/entities/saved_address.dart';
import '../../../addresses/presentation/providers/addresses_providers.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';

part 'profile_header_widgets.dart';
part 'profile_link_rows.dart';

/// Profile tab — Figma My profile.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  static const _bg = Color(0xFFF7F7F5);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final auth = ref.watch(authControllerProvider);
    final user = auth.user;
    final unread = ref.watch(unreadNotificationsCountProvider);
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: _bg,
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, top + 8, 20, 120),
        children: [
          _ProfileChrome(
            unread: unread,
            title: l10n.myProfile,
            subtitle: l10n.profileSubtitle,
          ),
          const SizedBox(height: 20),
          if (user == null) ...[
            EmptyState(
              icon: Icons.person_outline_rounded,
              title: l10n.guestProfileTitle,
              body: l10n.guestProfileBody,
              action: PrimaryButton(
                label: l10n.signIn,
                onPressed: () => context.push(RoutePaths.login),
              ),
            ),
            const SizedBox(height: 20),
            _SectionCard(
              children: [
                _LinkRow(
                  title: l10n.settings,
                  subtitle: l10n.settingsHint,
                  icon: Icons.tune_rounded,
                  onTap: () => context.push(RoutePaths.settings),
                ),
                const Divider(height: 1),
                _LinkRow(
                  title: l10n.menuAbout,
                  icon: Icons.info_outline_rounded,
                  onTap: () => context.push(RoutePaths.about),
                ),
                const Divider(height: 1),
                _LinkRow(
                  title: l10n.privacyPolicy,
                  icon: Icons.verified_user_outlined,
                  onTap: () => context.push(RoutePaths.privacy),
                ),
                const Divider(height: 1),
                _LinkRow(
                  title: l10n.termsAndDisclaimer,
                  icon: Icons.assignment_outlined,
                  onTap: () => context.push(RoutePaths.terms),
                ),
              ],
            ),
          ] else ...[
            _IdentityCard(
              name: user.name,
              phone: user.phone,
              email: user.email,
              photoUrl: user.profileImageUrl,
              onEdit: () => context.push(RoutePaths.editProfile),
            ),
            const SizedBox(height: 18),
            _SavedAddressesBlock(
              addresses: ref.watch(addressesProvider).valueOrNull ?? const [],
            ),
            const SizedBox(height: 18),
            _SectionCard(
              title: l10n.hereToHelp,
              children: [
                _LinkRow(
                  title: l10n.helpSupport,
                  subtitle: l10n.helpSupportHint,
                  icon: Icons.headset_mic_outlined,
                  onTap: () => context.push(RoutePaths.support),
                ),
                const Divider(height: 1),
                _LinkRow(
                  title: l10n.settings,
                  subtitle: l10n.settingsHint,
                  icon: Icons.tune_rounded,
                  onTap: () => context.push(RoutePaths.settings),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _SectionCard(
              title: l10n.privacySecurity,
              children: [
                _LinkRow(
                  title: (user.hasPassword
                      ? l10n.changePassword
                      : l10n.setPassword),
                  icon: Icons.lock_outline_rounded,
                  onTap: () => context.push(RoutePaths.changePassword),
                ),
                const Divider(height: 1),
                _LinkRow(
                  title: l10n.myWallet,
                  icon: Icons.account_balance_wallet_outlined,
                  trailing: Text(
                    context.money(user.walletBalance),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDeep,
                    ),
                  ),
                  onTap: () => context.push(RoutePaths.payments),
                ),
                const Divider(height: 1),
                _LinkRow(
                  title: l10n.loyaltyPoint,
                  icon: Icons.workspace_premium_outlined,
                  trailing: Text(
                    '${user.loyaltyPoints}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDeep,
                    ),
                  ),
                  onTap: () => context.push(RoutePaths.loyalty),
                ),
                const Divider(height: 1),
                _LinkRow(
                  title: l10n.savedCards,
                  icon: Icons.credit_card_rounded,
                  onTap: () => context.push(RoutePaths.paymentMethods),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _SectionCard(
              children: [
                _LinkRow(
                  title: l10n.menuAbout,
                  icon: Icons.info_outline_rounded,
                  onTap: () => context.push(RoutePaths.about),
                ),
                const Divider(height: 1),
                _LinkRow(
                  title: l10n.privacyPolicy,
                  icon: Icons.verified_user_outlined,
                  onTap: () => context.push(RoutePaths.privacy),
                ),
                const Divider(height: 1),
                _LinkRow(
                  title: l10n.termsAndDisclaimer,
                  icon: Icons.assignment_outlined,
                  onTap: () => context.push(RoutePaths.terms),
                ),
                const Divider(height: 1),
                _LinkRow(
                  title: l10n.signOut,
                  icon: Icons.logout_rounded,
                  destructive: true,
                  onTap: () async {
                    final ok = await confirmDialog(
                      context,
                      title: l10n.logoutConfirm,
                      confirmLabel: l10n.signOut,
                      cancelLabel: l10n.cancel,
                      destructive: true,
                    );
                    if (ok) {
                      await ref.read(authControllerProvider.notifier).signOut();
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 18),
            _InfoBanner(text: l10n.deliveringAcross),
          ],
        ],
      ),
    );
  }
}

class _ProfileChrome extends StatelessWidget {
  const _ProfileChrome({
    required this.unread,
    required this.title,
    required this.subtitle,
  });

  final int unread;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _RoundIcon(
              icon: Icons.arrow_back_ios_new_rounded,
              onTap: () => context.go(RoutePaths.home),
            ),
            const Spacer(),
            _RoundIcon(
              icon: Icons.headset_mic_outlined,
              onTap: () => context.push(RoutePaths.support),
            ),
            const SizedBox(width: 10),
            _RoundIcon(
              icon: Icons.notifications_none_rounded,
              badgeCount: unread,
              onTap: () => context.push(RoutePaths.notifications),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          title,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: AppColors.grey900,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.grey500,
            height: 1.3,
          ),
        ),
      ],
    );
  }
}
