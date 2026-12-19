import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/rush_page_chrome.dart';
import '../../../addresses/domain/entities/saved_address.dart';
import '../../../addresses/presentation/providers/addresses_providers.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';

part 'profile_header_widgets.dart';
part 'profile_link_rows.dart';

/// Profile tab — Figma My profile.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final auth = ref.watch(authControllerProvider);
    final user = auth.user;
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 120),
        children: [
          Container(
            color: const Color(0xFFF8FBF6),
            padding: EdgeInsets.fromLTRB(20, top + 8 < 40 ? 40 : top + 8, 20, 40),
            child: RushPageChrome(
              title: l10n.myProfile,
              subtitle: l10n.profileSubtitle,
              onBack: () => context.go(RoutePaths.home),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                  const SizedBox(height: 24),
                  _LinkRow(
                    title: l10n.settings,
                    subtitle: l10n.settingsHint,
                    icon: 'assets/figma/settings2.svg',
                    onTap: () => context.push(RoutePaths.settings),
                  ),
                ] else ...[
                  _IdentityCard(
                    name: user.name,
                    phone: user.phone,
                    email: user.email,
                    photoUrl: user.profileImageUrl,
                    onEdit: () => context.push(RoutePaths.editProfile),
                  ),
                  const SizedBox(height: 24),
                  _SavedAddressesBlock(
                    addresses:
                        ref.watch(addressesProvider).valueOrNull ?? const [],
                  ),
                  const SizedBox(height: 11),
                  _SectionCard(
                    title: l10n.hereToHelp,
                    children: [
                      _LinkRow(
                        title: l10n.helpSupport,
                        subtitle: l10n.helpSupportHint,
                        icon: 'assets/figma/headphones.svg',
                        onTap: () => context.push(RoutePaths.support),
                      ),
                      _LinkRow(
                        title: l10n.settings,
                        subtitle: l10n.settingsHint,
                        icon: 'assets/figma/settings2.svg',
                        onTap: () => context.push(RoutePaths.settings),
                      ),
                    ],
                  ),
                  const SizedBox(height: 11),
                  _InfoBanner(text: l10n.deliveringAcross),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
