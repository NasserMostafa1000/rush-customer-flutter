import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../payments/domain/entities/payment_card.dart';
import '../../../payments/presentation/providers/payments_providers.dart';

/// Card orders: choose a saved card or a new card (Stripe sheet).
/// The default card is preselected the first time.
class SavedCardPicker extends ConsumerStatefulWidget {
  const SavedCardPicker({super.key});

  @override
  ConsumerState<SavedCardPicker> createState() => _SavedCardPickerState();
}

class _SavedCardPickerState extends ConsumerState<SavedCardPicker> {
  bool _preselected = false;

  void _preselect(List<PaymentCard> cards) {
    if (_preselected) return;
    _preselected = true;
    final selected = ref.read(selectedSavedCardProvider);
    final usable = cards.where((c) => !c.expired).toList();
    if (selected != null && usable.any((c) => c.id == selected)) return;
    final def =
        usable.where((c) => c.isDefault).firstOrNull ?? usable.firstOrNull;
    Future.microtask(
      () => ref.read(selectedSavedCardProvider.notifier).state = def?.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cards = ref.watch(cardsProvider);
    final selected = ref.watch(selectedSavedCardProvider);

    return cards.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(12),
        child: Center(
          child: SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (list) {
        _preselect(list);
        return Padding(
          padding: const EdgeInsetsDirectional.only(start: 8, top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.payWithLabel,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.grey500,
                ),
              ),
              for (final c in list)
                _row(
                  selected: selected == c.id,
                  enabled: !c.expired,
                  icon: Icons.credit_card_rounded,
                  title: c.label,
                  subtitle: c.expired
                      ? '${c.expiry} · ${l10n.cardExpiredLabel}'
                      : c.expiry,
                  onTap: () =>
                      ref.read(selectedSavedCardProvider.notifier).state = c.id,
                ),
              _row(
                selected: selected == null,
                enabled: true,
                icon: Icons.add_card_rounded,
                title: l10n.newCardOption,
                onTap: () =>
                    ref.read(selectedSavedCardProvider.notifier).state = null,
              ),
              TextButton.icon(
                onPressed: () => context.push(RoutePaths.addCard),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(l10n.addCard),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _row({
    required bool selected,
    required bool enabled,
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 20,
              color: enabled
                  ? (selected ? AppColors.primary : AppColors.grey500)
                  : AppColors.grey200,
            ),
            const SizedBox(width: 10),
            Icon(icon, size: 20, color: AppColors.grey700),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: enabled ? AppColors.grey900 : AppColors.grey500,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.grey500,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
