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
              photoUrl: user.profileImageUrl,
              onEdit: () => context.push(RoutePaths.editProfile),
            ),
            const SizedBox(height: 18),
            _SavedAddressesBlock(
              addresses: ref.watch(addressesProvider).value ?? const [],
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
                  title: (user.hasPassword ? l10n.changePassword : l10n.setPassword),
                  icon: Icons.lock_outline_rounded,
                  onTap: () => context.push(RoutePaths.changePassword),
                ),
                const Divider(height: 1),
                _LinkRow(
                  title: l10n.myWallet,
                  icon: Icons.account_balance_wallet_outlined,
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
                  onTap: () => context.push(RoutePaths.payments),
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

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({
    required this.icon,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final label = badgeCount > 99 ? '99+' : '$badgeCount';
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(side: BorderSide(color: AppColors.grey200)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 20, color: AppColors.grey900),
              if (badgeCount > 0)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.white, width: 1.5),
                    ),
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({
    required this.name,
    required this.phone,
    required this.photoUrl,
    required this.onEdit,
  });

  final String name;
  final String phone;
  final String? photoUrl;
  final VoidCallback onEdit;

  static String maskPhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 8) return raw;
    final local = digits.startsWith('971') ? digits.substring(3) : digits;
    final tail = local.length >= 3 ? local.substring(local.length - 3) : local;
    return '+971 ** **** $tail';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        children: [
          UserAvatar(name: name, url: photoUrl, size: 84),
          const SizedBox(height: 12),
          Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.grey900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          maskPhone(phone),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.grey500,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: onEdit,
                        child: Text(
                          l10n.editProfile,
                          style: const TextStyle(
                            color: AppColors.primaryDeep,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _SavedAddressesBlock extends StatelessWidget {
  const _SavedAddressesBlock({required this.addresses});

  final List<SavedAddress> addresses;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    SavedAddress? home;
    for (final a in addresses) {
      if (a.label == AddressLabel.home) {
        home = a;
        break;
      }
    }
    home ??= addresses.isEmpty ? null : addresses.first;

    return _SectionCard(
      title: l10n.savedAddresses,
      children: [
        if (home != null)
          _LinkRow(
            title: home.label == AddressLabel.home
                ? l10n.labelHome
                : home.label == AddressLabel.work
                    ? l10n.labelWork
                    : l10n.labelOther,
            subtitle: home.address,
            icon: Icons.home_outlined,
            onTap: () => context.push(RoutePaths.addresses),
          ),
        if (home != null) const Divider(height: 1),
        _LinkRow(
          title: l10n.addNewAddress,
          icon: Icons.add_rounded,
          onTap: () => context.push(RoutePaths.addressEdit),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({this.title, required this.children});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Text(
                title!,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: AppColors.grey900,
                ),
              ),
            ),
          ...children,
        ],
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.title,
    required this.icon,
    required this.onTap,
    this.subtitle,
    this.trailing,
    this.destructive = false,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final Widget? trailing;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? AppColors.error : AppColors.grey900;
    final iconColor = destructive ? AppColors.error : AppColors.grey700;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: color,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grey500,
                        height: 1.3,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              trailing!,
              const SizedBox(width: 10),
            ],
            Icon(icon, color: iconColor, size: 22),
          ],
        ),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.primaryDeep,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
