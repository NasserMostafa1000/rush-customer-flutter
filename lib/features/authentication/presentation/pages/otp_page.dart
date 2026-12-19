import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/env_config.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/app_user.dart';
import '../auth_messages.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';

part 'otp_logic.dart';

/// Arguments passed to the OTP screen via `GoRouter.extra`.
class OtpArgs {
  const OtpArgs({
    required this.phone,
    this.isRegister = false,
    this.name = '',
    this.userType = UserType.personal,
    this.inviteCode = '',
    this.licenseNumber,
    this.licensePhotoPath,
    this.googleToken,
    this.socialProvider = AuthProvider.google,
  });

  final String phone;
  final bool isRegister;
  final String name;
  final UserType userType;
  final String inviteCode;

  /// Store sign-up only.
  final String? licenseNumber;
  final String? licensePhotoPath;

  /// Google ID token. When set, the verified phone finishes a Google login.
  final String? googleToken;

  /// Which provider issued [googleToken] (Google or Apple).
  final AuthProvider socialProvider;
}

/// Verify your number via Firebase Phone Auth, then create/login the Rush session.
class OtpPage extends ConsumerStatefulWidget {
  const OtpPage({super.key, required this.args});

  final OtpArgs args;

  @override
  ConsumerState<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends _OtpLogic {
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
              padding: EdgeInsets.fromLTRB(20, 40, 20, 24 + bottom),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.args.phone,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            height: 1.4,
                            color: Color(0xFF171717),
                          ),
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.start,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.pop(),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF245501),
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          l10n.otpChangeNumber,
                          style: const TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Stack(
                    children: [
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          children: [
                            for (var i = 0; i < 6; i++) ...[
                              if (i > 0) const SizedBox(width: 8),
                              _Box(
                                char: i < code.length ? code[i] : '',
                                active: i == code.length && _focus.hasFocus,
                                error: _error != null,
                              ),
                            ],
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
                  const SizedBox(height: 14),
                  Text(
                    l10n.otpValidFor,
                    style: const TextStyle(
                      color: Color(0xFF737373),
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: !waiting && !_sending ? _sendCode : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Color(0xFFE5E7E2)),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  waiting
                                      ? l10n.resendIn(_timerLabel)
                                      : l10n.resendCode,
                                  style: TextStyle(
                                    color: waiting
                                        ? const Color(0xFF171717)
                                        : AppColors.primary,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.otpDidntReceive,
                                  style: const TextStyle(
                                    color: Color(0xFF737373),
                                    fontSize: 12,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          SvgPicture.asset(
                            'assets/figma/rotate_ccw.svg',
                            width: 20,
                            height: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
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
                          'assets/figma/info.svg',
                          width: 18,
                          height: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.otpNeverShare,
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
                    label: l10n.verifyNumberCta,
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
