import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_colors.dart';

/// Full-screen "we're talking to your bank" while Stripe confirms the
/// payment (webhook). Returns true once the server reports it paid, false if
/// it is still pending after [timeout].
Future<bool> showBankConfirmation(
  BuildContext context,
  String orderId, {
  Duration timeout = const Duration(seconds: 60),
}) async {
  final paid = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, __, ___) =>
        _BankConfirmation(orderId: orderId, timeout: timeout),
    transitionBuilder: (_, anim, __, child) => FadeTransition(
      opacity: anim,
      child: ScaleTransition(
        scale: Tween(begin: 0.94, end: 1.0)
            .animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
        child: child,
      ),
    ),
  );
  return paid ?? false;
}

class _BankConfirmation extends ConsumerStatefulWidget {
  const _BankConfirmation({required this.orderId, required this.timeout});

  final String orderId;
  final Duration timeout;

  @override
  ConsumerState<_BankConfirmation> createState() => _BankConfirmationState();
}

class _BankConfirmationState extends ConsumerState<_BankConfirmation>
    with TickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();
  late final AnimationController _flow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();
  late final AnimationController _done = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  Timer? _poll;
  Timer? _messages;
  final _started = DateTime.now();
  int _step = 0;
  bool _paid = false;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _messages = Timer.periodic(const Duration(milliseconds: 2200), (_) {
      if (mounted && !_paid) setState(() => _step = (_step + 1) % 3);
    });
    _poll = Timer.periodic(const Duration(seconds: 2), (_) => _check());
    _check();
  }

  Future<void> _check() async {
    if (_checking || _paid) return;
    _checking = true;
    try {
      final res = await ref.read(dioProvider).get<Map<String, dynamic>>(
            ApiConstants.orderPaymentStatus(widget.orderId),
          );
      if (res.data?['paid'] == true) {
        _checking = false;
        await _finish(true);
        return;
      }
    } on Object {
      // Network hiccup: keep waiting until the timeout.
    } finally {
      _checking = false;
    }
    if (DateTime.now().difference(_started) >= widget.timeout) {
      await _finish(false);
    }
  }

  Future<void> _finish(bool paid) async {
    _poll?.cancel();
    _messages?.cancel();
    if (!mounted) return;
    if (paid) {
      setState(() => _paid = true);
      await _done.forward();
      await Future<void>.delayed(const Duration(milliseconds: 700));
    }
    if (mounted) Navigator.of(context).pop(paid);
  }

  @override
  void dispose() {
    _poll?.cancel();
    _messages?.cancel();
    _pulse.dispose();
    _flow.dispose();
    _done.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final messages = [
      l10n.bankContacting,
      l10n.bankVerifying,
      l10n.bankAlmostDone,
    ];
    final title = _paid ? l10n.bankPaymentConfirmed : messages[_step];

    return PopScope(
      canPop: false,
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: math.min(MediaQuery.sizeOf(context).width - 48, 360),
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 120,
                  child: _paid ? _successMark() : _connection(),
                ),
                const SizedBox(height: 24),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(0, 0.25),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  ),
                  child: Text(
                    title,
                    key: ValueKey(title),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.grey800,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _paid ? l10n.bankRedirecting : l10n.bankDontClose,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.grey500),
                ),
                const SizedBox(height: 18),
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
                      l10n.bankSecuredByStripe,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grey500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Phone ⇄ bank with data pulses travelling between them.
  Widget _connection() {
    Widget node(IconData icon, double phase) => AnimatedBuilder(
          animation: _pulse,
          builder: (_, child) {
            final t = (_pulse.value + phase) % 1;
            return Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 64 + 26 * t,
                  height: 64 + 26 * t,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(alpha: 0.18 * (1 - t)),
                  ),
                ),
                child!,
              ],
            );
          },
          child: Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primarySoft,
            ),
            child: Icon(icon, color: AppColors.primaryDeep, size: 30),
          ),
        );

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        node(Icons.smartphone_rounded, 0),
        SizedBox(
          width: 90,
          child: AnimatedBuilder(
            animation: _flow,
            builder: (_, __) => Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(5, (i) {
                final d = ((_flow.value * 5) - i).abs();
                final on = d < 1 ? 1 - d : 0.0;
                return Container(
                  width: 6 + 4 * on,
                  height: 6 + 4 * on,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color.lerp(
                      AppColors.grey300,
                      AppColors.primary,
                      on,
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
        node(Icons.account_balance_rounded, 0.5),
      ],
    );
  }

  Widget _successMark() => ScaleTransition(
        scale: CurvedAnimation(parent: _done, curve: Curves.elasticOut),
        child: Container(
          width: 96,
          height: 96,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary,
          ),
          child: const Icon(Icons.check_rounded, color: Colors.white, size: 56),
        ),
      );
}
