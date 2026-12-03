import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/env_config.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/app_user.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';

/// Arguments passed to the OTP screen via `GoRouter.extra`.
class OtpArgs {
  const OtpArgs({
    required this.phone,
    this.isRegister = false,
    this.name = '',
    this.userType = UserType.personal,
    this.inviteCode = '',
  });

  final String phone;
  final bool isRegister;
  final String name;
  final UserType userType;
  final String inviteCode;
}

/// Verify your number via Firebase Phone Auth, then create/login the Rush session.
class OtpPage extends ConsumerStatefulWidget {
  const OtpPage({super.key, required this.args});

  final OtpArgs args;

  @override
  ConsumerState<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends ConsumerState<OtpPage> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _seconds = 60;
  bool _loading = false;
  bool _sending = false;
  String? _error;
  String? _verificationId;
  int? _resendToken;

  @override
  void initState() {
    super.initState();
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focus.requestFocus();
      _sendCode();
    });
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _seconds = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_seconds <= 1) t.cancel();
      if (mounted) setState(() => _seconds = (_seconds - 1).clamp(0, 99));
    });
  }

  String get _timerLabel {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _sendCode() async {
    if (_sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: widget.args.phone,
        forceResendingToken: _resendToken,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (credential) async {
          await _finishWithCredential(credential);
        },
        verificationFailed: (e) {
          if (!mounted) return;
          setState(() {
            _sending = false;
            _error = e.message ?? e.code;
          });
        },
        codeSent: (verificationId, resendToken) {
          if (!mounted) return;
          setState(() {
            _sending = false;
            _verificationId = verificationId;
            _resendToken = resendToken;
          });
          _startTimer();
        },
        codeAutoRetrievalTimeout: (verificationId) {
          if (!mounted) return;
          setState(() => _verificationId = verificationId);
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _verify() async {
    final code = _controller.text.trim();
    final verificationId = _verificationId;
    if (code.length != 6 || verificationId == null) {
      setState(() => _error = context.l10n.invalidOtp);
      return;
    }
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: code,
    );
    await _finishWithCredential(credential);
  }

  Future<void> _finishWithCredential(PhoneAuthCredential credential) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final idToken = await result.user?.getIdToken();
      if (idToken == null || idToken.isEmpty) {
        throw Exception('Missing Firebase ID token');
      }

      final args = widget.args;
      final repo = ref.read(authRepositoryProvider);
      final sessionResult = args.isRegister
          ? await repo.register(
              provider: AuthProvider.phone,
              name: args.name.isEmpty ? 'Rush User' : args.name,
              phone: args.phone,
              socialToken: idToken,
              userType: args.userType,
              inviteCode: args.inviteCode,
              preferredLanguage: ref.read(localeProvider).languageCode,
            )
          : await repo.login(
              provider: AuthProvider.phone,
              phone: args.phone,
              socialToken: idToken,
            );
      if (!mounted) return;

      sessionResult.fold(
        (failure) => setState(() {
          _loading = false;
          _error = failure.message;
        }),
        (session) {
          ref.read(authControllerProvider.notifier).signIn(session);
          context.go(RoutePaths.home);
        },
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.message ?? e.code;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final code = _controller.text;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final waiting = _seconds > 0;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          AuthScreenHeader(
            title: l10n.verifyNumber,
            subtitle: l10n.otpEnterCode,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(24, 22, 24, 24 + bottom),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.args.phone,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: AppColors.grey900,
                          ),
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.start,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.pop(),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          l10n.otpChangeNumber,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Stack(
                    children: [
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            for (var i = 0; i < 6; i++)
                              _Box(
                                char: i < code.length ? code[i] : '',
                                active: i == code.length && _focus.hasFocus,
                                error: _error != null,
                              ),
                          ],
                        ),
                      ),
                      Positioned.fill(
                        child: Opacity(
                          opacity: 0,
                          child: TextField(
                            controller: _controller,
                            focusNode: _focus,
                            keyboardType: TextInputType.number,
                            maxLength: 6,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            onChanged: (v) {
                              setState(() => _error = null);
                              if (v.length == 6) _verify();
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: const TextStyle(
                        color: AppColors.error,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    l10n.otpValidFor,
                    style: const TextStyle(
                      color: AppColors.grey500,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: !waiting && !_sending ? _sendCode : null,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        waiting ? l10n.resendIn(_timerLabel) : l10n.resendCode,
                        style: TextStyle(
                          color:
                              waiting ? AppColors.grey700 : AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: !waiting && !_sending ? _sendCode : null,
                    borderRadius: BorderRadius.circular(8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.otpDidntReceive,
                            style: const TextStyle(
                              color: AppColors.grey500,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.refresh_rounded,
                          color: !waiting
                              ? AppColors.primary
                              : AppColors.grey300,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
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
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.otpNeverShare,
                            style: const TextStyle(
                              color: AppColors.primaryDeep,
                              fontSize: 13,
                              height: 1.4,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (EnvConfig.useMock) ...[
                    const SizedBox(height: 12),
                    Text(
                      l10n.otpDemoHint,
                      style: const TextStyle(
                        color: AppColors.grey500,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 28),
                  AuthPillButton(
                    label: l10n.verify,
                    loading: _loading || _sending,
                    onPressed: code.length == 6 && _verificationId != null
                        ? _verify
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.char, required this.active, required this.error});

  final String char;
  final bool active;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final color = error
        ? AppColors.error
        : active
            ? AppColors.primary
            : char.isNotEmpty
                ? AppColors.primary
                : AppColors.grey200;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 48,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: color,
          width: active || char.isNotEmpty ? 2 : 1.2,
        ),
      ),
      child: Text(
        char.isEmpty && active ? '—' : char,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: char.isEmpty && active
                  ? AppColors.primary
                  : AppColors.grey900,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
