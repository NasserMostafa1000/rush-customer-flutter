import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/rush_page_chrome.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../../domain/entities/payment_card.dart';
import '../providers/payments_providers.dart';

/// Saved Stripe cards: add, make default, delete.
class PaymentMethodsPage extends ConsumerWidget {
  const PaymentMethodsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: RushPageChrome.bg,
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, top + 8, 20, 40),
        children: [
          RushPageChrome(
            title: l10n.savedCards,
            subtitle: l10n.cardsHeaderSubtitle,
            unread: ref.watch(unreadNotificationsCountProvider),
          ),
          const SizedBox(height: 18),
          AsyncValueView<List<PaymentCard>>(
            value: ref.watch(cardsProvider),
            onRetry: () => ref.invalidate(cardsProvider),
            data: (list) => Column(
              children: [
                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      l10n.noSavedCards,
                      style: const TextStyle(color: AppColors.grey500),
                    ),
                  ),
                for (final c in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _CardTile(card: c),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _AddCardButton(
            label: l10n.addNewCard,
            onTap: () => context.push(RoutePaths.addCard),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.lock_rounded,
                size: 14,
                color: AppColors.grey500,
              ),
              const SizedBox(width: 6),
              Text(
                l10n.cardSecureNote,
                style: const TextStyle(fontSize: 11, color: AppColors.grey500),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CardTile extends ConsumerWidget {
  const _CardTile({required this.card});

  final PaymentCard card;

  Future<void> _act(BuildContext context, WidgetRef ref, String action) async {
    final l10n = context.l10n;
    final notifier = ref.read(cardsProvider.notifier);
    if (action == 'delete') {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.deleteCardTitle),
          content: Text(l10n.deleteCardBody(card.label)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.delete),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }
    try {
      action == 'delete'
          ? await notifier.remove(card.id)
          : await notifier.makeDefault(card.id);
    } on Object catch (e) {
      if (context.mounted) context.showSnackBar(e.toString(), isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = card.isDefault
        ? const [Color(0xFF0E5A3A), Color(0xFF2E9E5B)]
        : const [Color(0xFF2B3A33), Color(0xFF4A5A52)];
    return AspectRatio(
      aspectRatio: 1.75,
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 14, 6, 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: colors.first.withValues(alpha: 0.25),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  card.brandLabel,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const Spacer(),
                if (card.isDefault)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      l10n.defaultMethod,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                PopupMenuButton<String>(
                  icon: const Icon(
                    Icons.more_vert_rounded,
                    color: AppColors.white,
                  ),
                  onSelected: (v) => _act(context, ref, v),
                  itemBuilder: (_) => [
                    if (!card.isDefault)
                      PopupMenuItem(
                        value: 'default',
                        child: Text(l10n.makeDefault),
                      ),
                    PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
                  ],
                ),
              ],
            ),
            const Spacer(),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                '••••  ••••  ••••  ${card.last4}',
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 20,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.validThru,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.7),
                fontSize: 9,
                letterSpacing: 0.8,
              ),
            ),
            Text(
              card.expired
                  ? '${card.expiry} · ${l10n.cardExpiredLabel}'
                  : card.expiry,
              style: TextStyle(
                color: card.expired ? const Color(0xFFFFB4AB) : AppColors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddCardButton extends StatelessWidget {
  const _AddCardButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primarySoft,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary, width: 1.2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add_card_rounded, color: AppColors.primary),
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.primaryDeep,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
