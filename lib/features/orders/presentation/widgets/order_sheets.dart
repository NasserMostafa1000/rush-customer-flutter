import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/primary_button.dart';

/// Bottom sheet that collects a cancellation reason. Returns the reason.
Future<String?> showCancelOrderSheet(BuildContext context) {
  return showRushSheet<String>(
    context,
    builder: (_) => const _CancelSheet(),
  );
}

class _CancelSheet extends StatefulWidget {
  const _CancelSheet();

  @override
  State<_CancelSheet> createState() => _CancelSheetState();
}

class _CancelSheetState extends State<_CancelSheet> {
  final _otherCtrl = TextEditingController();
  String? _selected;

  @override
  void dispose() {
    _otherCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reasons = [
      l10n.cancelReasonPlansChanged,
      l10n.cancelReasonPickupTooLong,
      l10n.cancelReasonIncorrectDetails,
      l10n.cancelReasonBookedByMistake,
      l10n.cancelReasonOther,
    ];
    final isOther = _selected == l10n.cancelReasonOther;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.grey200,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(l10n.cancelReasonTitle, style: context.textTheme.titleLarge),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.primary,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.cancelFreeWhileFinding,
                    style: const TextStyle(
                      color: AppColors.primaryDeep,
                      fontSize: 13,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (final reason in reasons) ...[
            _ReasonTile(
              label: reason,
              selected: _selected == reason,
              onTap: () => setState(() => _selected = reason),
            ),
            const SizedBox(height: 8),
          ],
          if (isOther) ...[
            AppTextField(
              controller: _otherCtrl,
              hint: l10n.cancelReasonHint,
              maxLines: 2,
              required: true,
            ),
            const SizedBox(height: 12),
          ],
          PrimaryButton(
            label: l10n.keepOrder,
            variant: RushButtonVariant.outlined,
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: _selected == null
                  ? null
                  : () {
                      final value =
                          isOther ? _otherCtrl.text.trim() : _selected!;
                      if (isOther && value.isEmpty) return;
                      Navigator.of(context).pop(value);
                    },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFF8E8E8),
                foregroundColor: AppColors.grey900,
                disabledBackgroundColor: AppColors.grey100,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: Text(
                l10n.cancelOrder,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReasonTile extends StatelessWidget {
  const _ReasonTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primarySoft : AppColors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.grey200,
              width: selected ? 1.6 : 1,
            ),
            color: selected ? AppColors.primarySoft : AppColors.white,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: AppColors.grey900,
                    ),
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected ? AppColors.primary : AppColors.grey300,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Result of the rating sheet.
typedef RatingResult = ({int rating, String? comment});

Future<RatingResult?> showRateOrderSheet(BuildContext context) {
  return showRushSheet<RatingResult>(
    context,
    builder: (_) => const _RateSheet(),
  );
}

class _RateSheet extends StatefulWidget {
  const _RateSheet();

  @override
  State<_RateSheet> createState() => _RateSheetState();
}

class _RateSheetState extends State<_RateSheet> {
  final _controller = TextEditingController();
  int _rating = 5;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.rateDelivery, style: context.textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
            l10n.rateBody,
            style: context.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  onPressed: () => setState(() => _rating = i),
                  iconSize: 38,
                  icon: Icon(
                    i <= _rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: AppColors.secondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          AppTextField(
            controller: _controller,
            hint: l10n.commentHint,
            maxLines: 3,
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: l10n.submit,
            onPressed: () => Navigator.of(context).pop(
              (
                rating: _rating,
                comment: _controller.text.trim().isEmpty
                    ? null
                    : _controller.text.trim(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
