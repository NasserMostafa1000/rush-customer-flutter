import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/rush_card.dart';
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
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _CardTile(card: c),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => context.push(RoutePaths.addCard),
            icon: const Icon(Icons.add_card_rounded),
            label: Text(l10n.addCard),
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
    return RushCard(
      radius: 16,
      color: card.isDefault ? AppColors.primarySoft : null,
      borderColor: card.isDefault ? AppColors.primary : null,
      child: Row(
        children: [
          const Icon(Icons.credit_card_rounded, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(card.label, style: context.textTheme.titleSmall),
                Text(
                  card.expired
                      ? '${card.expiry} · ${l10n.cardExpiredLabel}'
                      : card.expiry,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: card.expired ? AppColors.error : null,
                  ),
                ),
              ],
            ),
          ),
          if (card.isDefault)
            StatusChip(label: l10n.defaultMethod, color: AppColors.primary),
          PopupMenuButton<String>(
            onSelected: (v) => _act(context, ref, v),
            itemBuilder: (_) => [
              if (!card.isDefault)
                PopupMenuItem(value: 'default', child: Text(l10n.makeDefault)),
              PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
            ],
          ),
        ],
      ),
    );
  }
}
