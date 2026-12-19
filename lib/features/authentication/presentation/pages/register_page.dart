import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/helpers/image_pick_helper.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../onboarding/presentation/providers/onboarding_providers.dart';
import '../../domain/entities/app_user.dart';
import '../auth_messages.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';
import 'otp_page.dart';

/// Sign Up — Figma Customer / Store.
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _storeName = TextEditingController();
  final _phone = TextEditingController();
  final _licence = TextEditingController();
  late final _inviteCode = TextEditingController(
    text: ref
        .read(sharedPreferencesProvider)
        .getString(StorageKeys.pendingInviteCode),
  );
  UserType _type = UserType.personal;
  File? _licensePhoto;
  bool _checkingPhone = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _storeName.dispose();
    _phone.dispose();
    _licence.dispose();
    _inviteCode.dispose();
    super.dispose();
  }

  Future<void> _pickLicense() async {
    try {
      final photo = await pickPhoto(context);
      if (photo != null && mounted) setState(() => _licensePhoto = photo);
    } on Object catch (_) {
      // Camera / gallery unavailable or permission denied.
      if (mounted) {
        context.showSnackBar(context.l10n.photoPickFailed, isError: true);
      }
    }
  }

  Future<void> _submit() async {
    if (_checkingPhone) return;
    if (!_formKey.currentState!.validate()) return;
    final isStore = _type == UserType.store;
    if (isStore && _licensePhoto == null) {
      context.showSnackBar(context.l10n.licencePhotoRequired, isError: true);
      return;
    }
    final phone = Formatters.uaePhone(_phone.text);
    setState(() {
      _error = null;
      _checkingPhone = true;
    });
    final result = await ref.read(authRepositoryProvider).lookupPhone(phone);
    if (!mounted) return;
    setState(() => _checkingPhone = false);
    final lookup = result.fold(
      (failure) {
        setState(() => _error = authFailureText(context.l10n, failure));
        return null;
      },
      (value) => value,
    );
    if (lookup == null) return;
    if (lookup.isDriver) {
      setState(() => _error = context.l10n.driverAccountUseDriverApp);
      return;
    }

    final displayName = isStore ? _storeName.text.trim() : _name.text.trim();
    context.push(
      RoutePaths.otp,
      extra: OtpArgs(
        phone: phone,
        isRegister: !lookup.exists,
        name: displayName,
        userType: lookup.userType == 'store' ? UserType.store : _type,
        inviteCode: _inviteCode.text.trim().toUpperCase(),
        licenseNumber: isStore ? _licence.text.trim() : null,
        licensePhotoPath: isStore ? _licensePhoto?.path : null,
      ),
    );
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
            title: l10n.signUpTitle,
            subtitle: l10n.createAccountSubtitle,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, 24, 20, 24 + bottom),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AccountTypeToggle(
                      type: _type,
                      onChanged: (v) => setState(() => _type = v),
                    ),
                    const SizedBox(height: 24),
                    if (isStore) ...[
                      AppTextField(
                        controller: _storeName,
                        label: l10n.storeNameOptional,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 16),
                    ] else ...[
                      AppTextField(
                        controller: _name,
                        label: l10n.fullName,
                        required: true,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 16),
                    ],
                    PhoneField(
                      controller: _phone,
                      label: l10n.mobileNumber,
                      textInputAction: TextInputAction.next,
                      validator: (v) => Formatters.isValidUaeMobile(v ?? '')
                          ? null
                          : l10n.invalidPhone,
                    ),
                    if (isStore) ...[
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _licence,
                        label: l10n.licenceNumber,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 16),
                      LicensePhotoUpload(
                        photo: _licensePhoto,
                        onTap: _pickLicense,
                      ),
                    ],
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _inviteCode,
                      label: l10n.inviteCodeOptional,
                      maxLength: 16,
                      textInputAction: TextInputAction.done,
                    ),
                    const SizedBox(height: 28),
                    if (_error != null) ...[
                      Text(
                        _error!,
                        style: const TextStyle(
                          color: AppColors.error,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    AuthPillButton(
                      label: l10n.createAccountCta,
                      loading: _checkingPhone,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: TextButton(
                        onPressed: _continueAsGuest,
                        child: Text(
                          l10n.continueAsGuest,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '${l10n.haveAccount} ',
                            style: const TextStyle(
                              color: Color(0xFF171717),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              if (context.canPop()) {
                                context.pop();
                              } else {
                                context.go(RoutePaths.login);
                              }
                            },
                            child: Text(
                              l10n.signIn,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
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
