import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../providers/profile_providers.dart';

/// Set password (no existing) or change password (current + new + confirm).
class ChangePasswordPage extends ConsumerStatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  ConsumerState<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends ConsumerState<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _saving = false;
  bool _showCurrent = false;
  bool _showPassword = false;
  bool _showConfirm = false;

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit({required bool hasPassword}) async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = context.l10n;
    setState(() => _saving = true);
    try {
      await ref.read(profileActionsProvider).updatePassword(
            password: _password.text,
            passwordConfirmation: _confirm.text,
            currentPassword: hasPassword ? _current.text : null,
          );
      if (!mounted) return;
      context
        ..showSnackBar(hasPassword ? l10n.passwordUpdated : l10n.passwordSet)
        ..pop();
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      context.showSnackBar(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    }
  }

  Widget _eye({required bool visible, required VoidCallback onTap}) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(
        visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: AppColors.grey500,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasPassword = ref.watch(currentUserProvider)?.hasPassword ?? false;
    final title = hasPassword ? l10n.changePassword : l10n.setPassword;
    final subtitle =
        hasPassword ? l10n.changePasswordSubtitle : l10n.setPasswordSubtitle;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F5),
      appBar: AppBar(
        title: Text(title),
        backgroundColor: const Color(0xFFF7F7F5),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Text(
              subtitle,
              style: const TextStyle(
                color: AppColors.grey500,
                height: 1.4,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 22),
            if (hasPassword) ...[
              AppTextField(
                controller: _current,
                label: l10n.currentPassword,
                required: true,
                obscureText: !_showCurrent,
                textInputAction: TextInputAction.next,
                suffix: _eye(
                  visible: _showCurrent,
                  onTap: () => setState(() => _showCurrent = !_showCurrent),
                ),
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _password,
                label: l10n.newPassword,
                required: true,
                obscureText: !_showPassword,
                textInputAction: TextInputAction.next,
                validator: (v) {
                  if (v == null || v.isEmpty) return l10n.fieldRequired;
                  if (v.length < 8) return l10n.passwordMinLength;
                  return null;
                },
                suffix: _eye(
                  visible: _showPassword,
                  onTap: () => setState(() => _showPassword = !_showPassword),
                ),
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _confirm,
                label: l10n.confirmNewPassword,
                required: true,
                obscureText: !_showConfirm,
                textInputAction: TextInputAction.done,
                validator: (v) {
                  if (v == null || v.isEmpty) return l10n.fieldRequired;
                  if (v != _password.text) return l10n.passwordMismatch;
                  return null;
                },
                suffix: _eye(
                  visible: _showConfirm,
                  onTap: () => setState(() => _showConfirm = !_showConfirm),
                ),
              ),
            ] else ...[
              AppTextField(
                controller: _password,
                label: l10n.newPassword,
                required: true,
                obscureText: !_showPassword,
                textInputAction: TextInputAction.next,
                validator: (v) {
                  if (v == null || v.isEmpty) return l10n.fieldRequired;
                  if (v.length < 8) return l10n.passwordMinLength;
                  return null;
                },
                suffix: _eye(
                  visible: _showPassword,
                  onTap: () => setState(() => _showPassword = !_showPassword),
                ),
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _confirm,
                label: l10n.confirmNewPassword,
                required: true,
                obscureText: !_showConfirm,
                textInputAction: TextInputAction.done,
                validator: (v) {
                  if (v == null || v.isEmpty) return l10n.fieldRequired;
                  if (v != _password.text) return l10n.passwordMismatch;
                  return null;
                },
                suffix: _eye(
                  visible: _showConfirm,
                  onTap: () => setState(() => _showConfirm = !_showConfirm),
                ),
              ),
            ],
            const SizedBox(height: 28),
            PrimaryButton(
              label: l10n.savePassword,
              loading: _saving,
              onPressed: () => _submit(hasPassword: hasPassword),
            ),
          ],
        ),
      ),
    );
  }
}
