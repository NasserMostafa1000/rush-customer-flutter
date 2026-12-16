import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/phone_code_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';

/// What deleting the account removes, from the server.
final deletionSummaryProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  final res = await ref
      .read(dioProvider)
      .get<Map<String, dynamic>>(ApiConstants.accountDeletionSummary);
  return Map<String, dynamic>.from(res.data?['summary'] as Map? ?? const {});
});

String _errorText(Object e) {
  if (e is DioException && e.error is ServerException) {
    return (e.error! as ServerException).message;
  }
  return e.toString().replaceFirst('Exception: ', '');
}

/// Explains every loss before the account is deleted, then confirms with the
/// password (if the account has one) or a fresh SMS code to its phone.
class DeleteAccountPage extends ConsumerStatefulWidget {
  const DeleteAccountPage({super.key});

  @override
  ConsumerState<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends ConsumerState<DeleteAccountPage> {
  final _codes = PhoneCodeService();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _reason = TextEditingController();
  bool _understood = false;
  bool _codeSent = false;
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    _password.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _sendCode(String phone) async {
    setState(() => _busy = true);
    try {
      await _codes.send(phone);
      if (!mounted) return;
      setState(() => _codeSent = true);
      context.showSnackBar(context.l10n.deleteCodeSent);
    } on Object catch (e) {
      if (mounted) context.showSnackBar(_errorText(e), isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete({required bool needsPassword}) async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      final body = <String, dynamic>{
        'confirm': true,
        if (_reason.text.trim().isNotEmpty) 'reason': _reason.text.trim(),
      };
      if (needsPassword) {
        body['password'] = _password.text;
      } else {
        body['otp_token'] = await _codes.tokenFor(_code.text.trim());
      }
      await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>(ApiConstants.accountDelete, data: body);
      if (!mounted) return;
      context.showSnackBar(l10n.accountDeleted);
      await ref.read(authControllerProvider.notifier).signOut();
    } on Object catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        context.showSnackBar(_errorText(e), isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final summary = ref.watch(deletionSummaryProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F5),
      appBar: AppBar(
        title: Text(l10n.deleteAccount),
        backgroundColor: const Color(0xFFF7F7F5),
      ),
      body: summary.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(_errorText(e), textAlign: TextAlign.center),
          ),
        ),
        data: (s) => _body(context, s),
      ),
    );
  }

  Widget _body(BuildContext context, Map<String, dynamic> s) {
    final l10n = context.l10n;
    final points = (s['loyalty_points'] as num?)?.toInt() ?? 0;
    final wallet = double.tryParse('${s['wallet_balance']}') ?? 0;
    final addresses = (s['saved_addresses'] as num?)?.toInt() ?? 0;
    final cards = (s['saved_cards'] as num?)?.toInt() ?? 0;
    final orders = (s['orders'] as num?)?.toInt() ?? 0;
    final blockers = (s['blockers'] as List?)?.cast<String>() ?? const [];
    final needsPassword = s['needs_password'] == true;
    final phone = '${s['phone'] ?? ''}';
    final canDelete = blockers.isEmpty;
    final ready = _understood &&
        canDelete &&
        (needsPassword
            ? _password.text.isNotEmpty
            : _codeSent && _code.text.trim().length >= 6);

    final losses = <(IconData, String)>[
      (Icons.person_off_rounded, l10n.deleteLossProfile),
      if (points > 0) (Icons.stars_rounded, l10n.deleteLossPoints('$points')),
      if (wallet > 0)
        (
          Icons.account_balance_wallet_rounded,
          l10n.deleteLossWallet(wallet.toStringAsFixed(2)),
        ),
      if (addresses > 0)
        (Icons.location_on_rounded, l10n.deleteLossAddresses('$addresses')),
      if (cards > 0)
        (Icons.credit_card_rounded, l10n.deleteLossCards('$cards')),
      if (orders > 0)
        (Icons.receipt_long_rounded, l10n.deleteLossOrders('$orders')),
      (Icons.devices_rounded, l10n.deleteLossDevices),
      (Icons.restore_rounded, l10n.deleteLossNoRestore),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF1F1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF9BEBE)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: AppColors.error,
                size: 32,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.deleteWarningTitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: AppColors.error,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          l10n.deleteWhatYouLose,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        const SizedBox(height: 10),
        for (final (icon, text) in losses)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 20, color: AppColors.error),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text,
                    style: const TextStyle(fontSize: 14, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        if (!canDelete) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7E6),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFF9DCA4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.deleteBlockedTitle,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                for (final b in blockers)
                  Text(
                    '• ${switch (b) {
                      'open_orders' => l10n.deleteBlockedOrders,
                      'wallet_debt' => l10n.deleteBlockedDebt,
                      _ => l10n.deleteBlockedPayout,
                    }}',
                    style: const TextStyle(height: 1.5),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        AppTextField(
          controller: _reason,
          label: l10n.deleteReasonOptional,
          maxLines: 2,
        ),
        const SizedBox(height: 10),
        CheckboxListTile(
          value: _understood,
          onChanged: canDelete
              ? (v) => setState(() => _understood = v ?? false)
              : null,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          activeColor: AppColors.error,
          title: Text(
            l10n.deleteUnderstand,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 8),
        if (needsPassword)
          AppTextField(
            controller: _password,
            label: l10n.deleteEnterPassword,
            obscureText: true,
            onChanged: (_) => setState(() {}),
          )
        else ...[
          Text(
            l10n.deleteCodeHint(phone),
            style: const TextStyle(color: AppColors.grey600, height: 1.4),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: _code,
                  label: l10n.deleteCodeLabel,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 10),
              TextButton(
                onPressed: _busy || !canDelete || !_understood
                    ? null
                    : () => _sendCode(phone),
                child: Text(_codeSent ? l10n.resendCode : l10n.sendCode),
              ),
            ],
          ),
        ],
        const SizedBox(height: 20),
        PrimaryButton(
          label: l10n.deleteAccountForever,
          loading: _busy,
          color: AppColors.error,
          onPressed: ready ? () => _delete(needsPassword: needsPassword) : null,
        ),
      ],
    );
  }
}
