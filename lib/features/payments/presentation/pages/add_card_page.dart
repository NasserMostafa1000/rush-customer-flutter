import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/rush_card.dart';
import '../providers/payments_providers.dart';

/// Saves a card with a Stripe SetupIntent. The card number and CVV are typed
/// only into Stripe's own sheet; Rush keeps the brand, last 4 and expiry.
class AddCardPage extends ConsumerStatefulWidget {
  const AddCardPage({super.key});

  @override
  ConsumerState<AddCardPage> createState() => _AddCardPageState();
}

class _AddCardPageState extends ConsumerState<AddCardPage> {
  bool _consent = false;
  bool _saving = false;

  Future<void> _add() async {
    final l10n = context.l10n;
    setState(() => _saving = true);
    try {
      final card = await ref.read(cardsProvider.notifier).addWithStripe();
      if (!mounted) return;
      // The new card is the obvious choice for the order being placed.
      ref.read(selectedSavedCardProvider.notifier).state = card.id;
      context
        ..showSnackBar(l10n.cardAdded)
        ..pop(card.id);
    } on CardSetupCancelled {
      if (mounted) setState(() => _saving = false);
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      context.showSnackBar(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.addCard)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          RushCard(
            radius: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.credit_card_rounded,
                  color: AppColors.primary,
                  size: 36,
                ),
                const SizedBox(height: 12),
                Text(l10n.saveCardTitle, style: context.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(
                  l10n.saveCardBody,
                  style: context.textTheme.bodyMedium
                      ?.copyWith(color: AppColors.grey700),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(
                      Icons.lock_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.cardSecureNote,
                        style: context.textTheme.bodySmall
                            ?.copyWith(color: AppColors.grey500),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          CheckboxListTile(
            value: _consent,
            onChanged:
                _saving ? null : (v) => setState(() => _consent = v ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            activeColor: AppColors.primary,
            title:
                Text(l10n.saveCardConsent, style: context.textTheme.bodySmall),
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: l10n.addCardSecurely,
            loading: _saving,
            onPressed: _consent ? _add : null,
          ),
        ],
      ),
    );
  }
}
