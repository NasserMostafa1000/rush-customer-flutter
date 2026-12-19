import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/image_pick_helper.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/figma_choice.dart';
import '../../../../shared/widgets/rush_page_chrome.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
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

    return Scaffold(
      backgroundColor: AppColors.white,
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 56),
        child: SizedBox(
          height: 56,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: const StadiumBorder(),
              textStyle: const TextStyle(
                fontFamily: 'Inter',
                fontFamilyFallback: ['Tajawal'],
                fontSize: 17,
                fontWeight: FontWeight.w500,
              ),
            ),
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.white,
                    ),
                  )
                : Text(l10n.saveChanges),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: FigmaHeaderPage(
          header: RushPageChrome(
            title: l10n.editProfile,
            subtitle: l10n.editProfileSubtitle,
          ),
          children: [
            Row(
              children: [
                UserAvatar(
                  name: _name.text,
                  url: user?.profileImageUrl,
                  size: 64,
                ),
                const SizedBox(width: 16),
                TextButton(
                  onPressed: _uploading ? null : _changePhoto,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF245501),
                    padding: EdgeInsets.zero,
                  ),
                  child: Text(
                    l10n.changePhoto,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: ['Tajawal'],
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _name,
              label: l10n.fullName,
              labelSize: 12,
              required: true,
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _email,
              label: l10n.emailLabel,
              labelSize: 12,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                final value = (v ?? '').trim();
                if (value.isEmpty) return null;
                return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)
                    ? null
                    : l10n.fieldRequired;
              },
            ),
            const SizedBox(height: 14),
            Directionality(
              textDirection: TextDirection.ltr,
              child: AppTextField(
                label: l10n.mobileNumberRegion,
              labelSize: 12,
                initialValue: user?.phone,
                readOnly: true,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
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
                      l10n.changeMobileRequiresSms,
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
          ],
        ),
      ),
    );
  }
}
