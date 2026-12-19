import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/rush_page_chrome.dart';

/// Bottom sheet that collects a cancellation reason. Returns the reason.
Future<String?> showCancelOrderSheet(BuildContext context, {String? orderId}) {
  return Navigator.of(context).push<String>(
    MaterialPageRoute(builder: (_) => _CancelSheet(orderId: orderId)),
  );
}

class _CancelSheet extends StatefulWidget {
  const _CancelSheet({this.orderId});

  final String? orderId;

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

    final canCancel =
        _selected != null && (!isOther || _otherCtrl.text.trim().isNotEmpty);
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: RushPageChrome.bg,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 40, 20, 40),
                child: RushPageChrome(
                  title: l10n.cancelDeliveryTitle,
                  subtitle: l10n.cancelDeliverySubtitle,
                  onBack: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
              children: [
                if (widget.orderId != null) ...[
                  Text(
                    '#${widget.orderId}',
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF171717),
                    ),
                  ),
                  const SizedBox(height: 7),
                ],
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5FAEE),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SvgPicture.asset(
                        'assets/figma/info_green.svg',
                        width: 18,
                        height: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.cancelFreeWhileFinding,
                          style: const TextStyle(
                            color: Color(0xFF245501),
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 7),
                for (final reason in reasons) ...[
                  _ReasonTile(
                    label: reason,
                    selected: _selected == reason,
                    onTap: () => setState(() => _selected = reason),
                  ),
                  const SizedBox(height: 7),
                ],
                if (isOther) ...[
                  AppTextField(
                    controller: _otherCtrl,
                    hint: l10n.cancelReasonHint,
                    maxLines: 2,
                    required: true,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 56,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF171717),
                      side: const BorderSide(color: Color(0xFF6B9608)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(64),
                      ),
                    ),
                    child: Text(
                      l10n.keepOrder,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 56,
                  child: FilledButton(
                    onPressed: !canCancel
                        ? null
                        : () {
                            final value =
                                isOther ? _otherCtrl.text.trim() : _selected!;
                            Navigator.of(context).pop(value);
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0x3DFF9E97),
                      foregroundColor: Colors.black,
                      disabledBackgroundColor: const Color(0x1FFF9E97),
                      disabledForegroundColor: const Color(0xFF737373),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(64),
                      ),
                    ),
                    child: Text(
                      l10n.cancelOrder,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 58),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF5FAEE) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? const Color(0xFF65A30D) : const Color(0xFFE5E7E2),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  height: 1.4,
                  color: Color(0xFF171717),
                ),
              ),
            ),
            const SizedBox(width: 12),
            SvgPicture.asset(
              selected
                  ? 'assets/figma/choice_on.svg'
                  : 'assets/figma/choice_off.svg',
              width: 20,
              height: 20,
            ),
          ],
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
