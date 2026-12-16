import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/image_pick_helper.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/rush_page_chrome.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../providers/profile_providers.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  bool _saving = false;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    _name = TextEditingController(text: user?.name ?? '');
    _email = TextEditingController(text: user?.email ?? '');
    _refreshUser();
  }

  /// Latest account from the server (e.g. email linked from Google).
  Future<void> _refreshUser() async {
    final me = await ref.read(authRepositoryProvider).me();
    if (!mounted) return;
    me.fold((_) {}, (u) {
      ref.read(authControllerProvider.notifier).updateUser(u);
      if (_email.text.trim().isEmpty && (u.email ?? '').isNotEmpty) {
        _email.text = u.email!;
      }
    });
  }

  Future<void> _changePhoto() async {
    final l10n = context.l10n;
    final file = await pickPhoto(context);
    if (file == null || !mounted) return;
    setState(() => _uploading = true);
    try {
      await ref.read(profileActionsProvider).update(photo: file);
      if (!mounted) return;
      context.showSnackBar(l10n.profileUpdated);
    } on Object catch (e) {
      if (!mounted) return;
      context.showSnackBar(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = context.l10n;
    setState(() => _saving = true);
    try {
      await ref.read(profileActionsProvider).update(
            name: _name.text.trim(),
            email: _email.text.trim(),
          );
      if (!mounted) return;
      context
        ..showSnackBar(l10n.profileUpdated)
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = ref.watch(currentUserProvider);

    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: RushPageChrome.bg,
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: PrimaryButton(
          label: l10n.saveChanges,
          loading: _saving,
          onPressed: _save,
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.fromLTRB(20, top + 8, 20, 24),
          children: [
            RushPageChrome(
              title: l10n.editProfile,
              subtitle: l10n.editProfileSubtitle,
              unread: ref.watch(unreadNotificationsCountProvider),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                UserAvatar(
                  name: _name.text,
                  url: user?.profileImageUrl,
                  size: 56,
                ),
                const SizedBox(width: 14),
                TextButton(
                  onPressed: _uploading ? null : _changePhoto,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryDeep,
                    padding: EdgeInsets.zero,
                  ),
                  child: Text(
                    l10n.changePhoto,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            AppTextField(
              controller: _name,
              label: l10n.fullName,
              required: true,
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _email,
              label: l10n.emailLabel,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                final value = (v ?? '').trim();
                if (value.isEmpty) return null;
                return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)
                    ? null
                    : l10n.fieldRequired;
              },
            ),
            const SizedBox(height: 16),
            Directionality(
              textDirection: TextDirection.ltr,
              child: AppTextField(
                label: l10n.mobileNumberRegion,
                initialValue: user?.phone,
                readOnly: true,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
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
                      l10n.changeMobileRequiresSms,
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
          ],
        ),
      ),
    );
  }
}
