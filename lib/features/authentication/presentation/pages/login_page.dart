import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../onboarding/presentation/providers/onboarding_providers.dart';
import '../../data/apple_sign_in.dart';
import '../../data/google_sign_in.dart';
import '../../domain/entities/app_user.dart';
import '../auth_messages.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';
import 'otp_page.dart';

/// Sign In — Figma Customer / Store.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _storeName = TextEditingController();
  UserType _type = UserType.personal;
  bool _checkingPhone = false;
  bool _googleLoading = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _storeName.dispose();
    super.dispose();
  }

  /// The number belongs to the other account type (store vs customer).
  String _wrongTypeText(String actual) => actual == 'store'
      ? context.l10n.accountIsStore
      : context.l10n.accountIsPersonal;

  /// Sign In: existing phone → OTP. Unknown numbers stay here.
  Future<void> _continue() async {
    if (_checkingPhone) return;
    if (!_formKey.currentState!.validate()) return;
    final phone = Formatters.uaePhone(_phone.text);
    setState(() {
      _error = null;
      _checkingPhone = true;
    });
    final result = await ref.read(authRepositoryProvider).lookupPhone(phone);
    if (!mounted) return;
    setState(() => _checkingPhone = false);
    result.fold(
      (failure) =>
          setState(() => _error = authFailureText(context.l10n, failure)),
      (lookup) {
        if (!lookup.exists) {
          setState(() => _error = context.l10n.accountNotFound);
          return;
        }
        if (lookup.isDriver) {
          setState(() => _error = context.l10n.driverAccountUseDriverApp);
          return;
        }
        if (lookup.userType != null && lookup.userType != _type.name) {
          setState(() => _error = _wrongTypeText(lookup.userType!));
          return;
        }
        context.push(
          RoutePaths.otp,
          extra: OtpArgs(
            phone: phone,
            userType: lookup.userType == 'store' ? UserType.store : _type,
            name: _storeName.text.trim(),
          ),
        );
      },
    );
  }

  Future<void> _continueWithGoogle() =>
      _continueWithSocial(AuthProvider.google);

  /// Google and Apple share one flow: same account checks, then the SMS code.
  Future<void> _continueWithSocial(AuthProvider provider) async {
    if (provider == AuthProvider.apple && !appleSignInSupported) {
      setState(() => _error = context.l10n.appleSignInUnavailable);
      return;
    }
    if (_googleLoading) return;
    if (!_formKey.currentState!.validate()) return;
    final phone = Formatters.uaePhone(_phone.text);
    setState(() {
      _error = null;
      _googleLoading = true;
    });
    try {
      final google = provider == AuthProvider.apple
          ? await signInWithApple()
          : await signInWithGoogle();
      if (!mounted) return;
      if (google == null) {
        setState(() => _googleLoading = false);
        return;
      }
      final result = await ref.read(authRepositoryProvider).lookupPhone(phone);
      if (!mounted) return;
      result.fold(
        (failure) => setState(() {
          _googleLoading = false;
          _error = authFailureText(context.l10n, failure);
        }),
        (lookup) {
          setState(() => _googleLoading = false);
          if (!lookup.exists) {
            setState(() => _error = context.l10n.accountNotFound);
            return;
          }
          if (lookup.isDriver) {
            setState(() => _error = context.l10n.driverAccountUseDriverApp);
            return;
          }
          if (lookup.userType != null && lookup.userType != _type.name) {
            setState(() => _error = _wrongTypeText(lookup.userType!));
            return;
          }
          context.push(
            RoutePaths.otp,
            extra: OtpArgs(
              phone: phone,
              userType: lookup.userType == 'store' ? UserType.store : _type,
              name: google.name ?? _storeName.text.trim(),
              inviteCode: ref
                      .read(sharedPreferencesProvider)
                      .getString(StorageKeys.pendingInviteCode) ??
                  '',
              googleToken: google.idToken,
              socialProvider: provider,
            ),
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _googleLoading = false;
        _error = _googleSignInMessage(e);
      });
    }
  }

  String _googleSignInMessage(Object error) {
    final text = error.toString();
    final setupMissing = text.contains('GIDClientID') ||
        text.contains('No active configuration') ||
        text.contains('URL schemes');
    if (!setupMissing) return text;
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    return arabic
        ? 'تعذر فتح تسجيل جوجل. إعداد الدخول غير مكتمل.'
        : 'Google sign-in could not start. The sign-in setup is incomplete.';
  }

  void _continueAsGuest() {
    ref.read(onboardingCompletedProvider.notifier).complete();
    context.go(RoutePaths.home);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final isStore = _type == UserType.store;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          AuthScreenHeader(
            title: l10n.welcomeBack,
            subtitle: l10n.signInSubtitle,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(24, 22, 24, 24 + bottom),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AccountTypeToggle(
                      type: _type,
                      onChanged: (v) => setState(() => _type = v),
                    ),
                    const SizedBox(height: 22),
                    if (isStore) ...[
                      AppTextField(
                        controller: _storeName,
                        label: l10n.storeNameOptional,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 16),
                    ],
                    PhoneField(
                      controller: _phone,
                      label: l10n.mobileNumber,
                      textInputAction: TextInputAction.done,
                      validator: (v) => Formatters.isValidUaeMobile(v ?? '')
                          ? null
                          : l10n.invalidPhone,
                    ),
                    const SizedBox(height: 22),
                    const OrDivider(),
                    const SizedBox(height: 18),
                    SocialButton(
                      label: l10n.continueWithGoogle,
                      leading: Image.asset(
                        AssetPaths.iconGoogle,
                        width: 24,
                        height: 24,
                        filterQuality: FilterQuality.high,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.g_mobiledata_rounded,
                          size: 24,
                        ),
                      ),
                      onPressed: _googleLoading ? null : _continueWithGoogle,
                    ),
                    const SizedBox(height: 12),
                    SocialButton(
                      label: l10n.continueWithApple,
                      leading: Image.asset(
                        AssetPaths.iconApple,
                        width: 24,
                        height: 24,
                        filterQuality: FilterQuality.high,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.apple, size: 24),
                      ),
                      onPressed: _googleLoading
                          ? null
                          : () => _continueWithSocial(AuthProvider.apple),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _error!,
                        style: const TextStyle(
                          color: AppColors.error,
                          fontSize: 13,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Center(
                      child: TextButton(
                        onPressed: _continueAsGuest,
                        child: Text(
                          l10n.continueAsGuest,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    AuthPillButton(
                      label: l10n.signIn,
                      loading: _checkingPhone,
                      onPressed: _continue,
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '${l10n.newToRush} ',
                            style: const TextStyle(
                              color: AppColors.grey700,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => context.push(RoutePaths.register),
                            child: Text(
                              l10n.createAccount,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Center(
                      child: TextButton(
                        onPressed: () =>
                            context.push(RoutePaths.recoverAccount),
                        child: Text(
                          tr('Lost access to your account?'),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.grey700,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
