import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/localization/tr.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/services/phone_code_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import 'account_api.dart';
import 'recovery_widgets.dart';

/// "Lost access to your number?" for customers: prove the account with its
/// password or an email code, prove the new number by SMS, and the account
/// moves to the new number at once.
class RecoverAccountPage extends ConsumerStatefulWidget {
  const RecoverAccountPage({super.key});

  @override
  ConsumerState<RecoverAccountPage> createState() => _RecoverAccountPageState();
}

class _RecoverAccountPageState extends ConsumerState<RecoverAccountPage> {
  int _step = 0; // 0 old phone, 1 method, 2 proof, 3 new phone, 4 done
  bool _busy = false;
  Map<String, dynamic>? _options;
  String? _method;

  final _oldPhone = TextEditingController();
  final _password = TextEditingController();
  final _emailCode = TextEditingController();
  final _newPhone = TextEditingController();
  final _newCode = TextEditingController();
  final _newSms = PhoneCodeService();
  bool _emailSent = false;
  bool _newSent = false;

  @override
  void dispose() {
    for (final c in [_oldPhone, _password, _emailCode, _newPhone, _newCode]) {
      c.dispose();
    }
    super.dispose();
  }

  void _toast(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _run(Future<void> Function() job) async {
    setState(() => _busy = true);
    try {
      await job();
    } catch (e) {
      _toast(apiError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Dio get _dio => ref.read(dioProvider);

  Future<void> _loadOptions() => _run(() async {
        final r = await _dio.post<dynamic>(
          ApiConstants.recoveryOptions,
          data: {'old_phone': _oldPhone.text.trim()},
        );
        _options = apiData(r, 'options');
        setState(() => _step = 1);
      });

  Future<void> _sendEmailCode() => _run(() async {
        await _dio.post<dynamic>(
          ApiConstants.recoveryEmailCode,
          data: {'old_phone': _oldPhone.text.trim()},
        );
        setState(() => _emailSent = true);
        _toast(tr('We emailed you a 6-digit code'));
      });

  Future<void> _sendNew() => _run(() async {
        await _newSms.send(_newPhone.text.trim());
        setState(() => _newSent = true);
        _toast(tr('Code sent by SMS'));
      });

  Future<void> _submit() => _run(() async {
        final token = await _newSms.tokenFor(_newCode.text.trim());
        await _dio.post<dynamic>(
          ApiConstants.recovery,
          data: {
            'old_phone': _oldPhone.text.trim(),
            'new_phone': _newPhone.text.trim(),
            'new_phone_token': token,
            'method': _method,
            if (_method == 'password') 'password': _password.text,
            if (_method == 'email') 'email_code': _emailCode.text.trim(),
          },
        );
        setState(() => _step = 4);
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('Recover your account'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (_step < 4) _progress(),
            const SizedBox(height: 20),
            ...switch (_step) {
              0 => _oldPhoneStep(),
              1 => _methodStep(),
              2 => _proofStep(),
              3 => _newPhoneStep(),
              _ => _doneStep(),
            },
          ],
        ),
      ),
    );
  }

  Widget _progress() => Row(
        children: [
          for (var i = 0; i < 4; i++)
            Expanded(
              child: Container(
                height: 4,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: i <= _step ? AppColors.primary : AppColors.grey200,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
        ],
      );

  Widget _title(String t, String sub) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(sub, style: const TextStyle(color: AppColors.grey600)),
          const SizedBox(height: 18),
        ],
      );

  List<Widget> _oldPhoneStep() => [
        _title(
          tr('Lost access to your number?'),
          tr('Enter the phone number your account is registered with.'),
        ),
        AppTextField(
          controller: _oldPhone,
          label: tr('Old phone number'),
          hint: '05X XXX XXXX',
          keyboardType: TextInputType.phone,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          label: tr('Continue'),
          loading: _busy,
          onPressed: _oldPhone.text.trim().length >= 9 ? _loadOptions : null,
        ),
      ];

  List<Widget> _methodStep() {
    final o = _options ?? const {};
    void pick(String id) => setState(() {
          _method = id;
          _step = 2;
        });
    final hasAny = o['password'] == true || o['email'] != null;
    return [
      _title(
        tr('How do you want to verify?'),
        hasAny
            ? tr('Choose one way to prove the account is yours.')
            : tr(
                'This account has no password or email. Contact support to recover it.',),
      ),
      if (o['password'] == true)
        RecoveryMethodCard(
          icon: Icons.lock_outline_rounded,
          title: tr('By password'),
          subtitle: tr('The password you set on your account'),
          onTap: () => pick('password'),
        ),
      if (o['email'] != null)
        RecoveryMethodCard(
          icon: Icons.mail_outline_rounded,
          title: tr('By email'),
          subtitle: '${tr('Code to')} ${o['email']}',
          onTap: () => pick('email'),
        ),
    ];
  }

  List<Widget> _proofStep() {
    if (_method == 'password') {
      return [
        _title(
          tr('Verify by password'),
          tr('Enter the password of your account.'),
        ),
        AppTextField(
          controller: _password,
          label: tr('Password'),
          obscureText: true,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          label: tr('Continue'),
          onPressed: _password.text.isNotEmpty
              ? () => setState(() => _step = 3)
              : null,
        ),
      ];
    }
    return [
      _title(
        tr('Verify by email'),
        '${tr('We will send a code to')} ${_options?['email']}',
      ),
      if (!_emailSent)
        PrimaryButton(
          label: tr('Send code'),
          loading: _busy,
          onPressed: _sendEmailCode,
        )
      else ...[
        AppTextField(
          controller: _emailCode,
          label: tr('Email code'),
          keyboardType: TextInputType.number,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          label: tr('Continue'),
          onPressed: _emailCode.text.trim().length == 6
              ? () => setState(() => _step = 3)
              : null,
        ),
      ],
    ];
  }

  List<Widget> _newPhoneStep() => [
        _title(
          tr('Your new phone number'),
          tr('Your account moves to this number once the code is confirmed.'),
        ),
        AppTextField(
          controller: _newPhone,
          label: tr('New phone number'),
          keyboardType: TextInputType.phone,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        if (_newSent)
          AppTextField(
            controller: _newCode,
            label: tr('SMS code'),
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
        const SizedBox(height: 20),
        PrimaryButton(
          label: _newSent ? tr('Change my number') : tr('Send code'),
          loading: _busy,
          onPressed: !_newSent
              ? (_newPhone.text.trim().length >= 9 ? _sendNew : null)
              : (_newCode.text.trim().length >= 6 ? _submit : null),
        ),
      ];

  List<Widget> _doneStep() => [
        const Icon(Icons.verified_rounded, color: AppColors.primary, size: 72),
        const SizedBox(height: 12),
        Text(
          tr('Your number was changed'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          tr('Sign in now with your new number.'),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          label: tr('Back to sign in'),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ];
}
