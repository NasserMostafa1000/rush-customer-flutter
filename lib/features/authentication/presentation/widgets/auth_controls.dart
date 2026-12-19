part of 'auth_widgets.dart';

/// Full-width olive CTA matching Figma pill buttons.
class AuthPillButton extends StatelessWidget {
  const AuthPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.grey300,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(64),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontFamilyFallback: ['Tajawal'],
            fontWeight: FontWeight.w500,
            fontSize: 17,
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: AppColors.white,
                ),
              )
            : Text(label),
      ),
    );
  }
}

/// EN / AR toggle placed in auth app bars.
class LanguageToggle extends ConsumerWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAr = ref.watch(localeProvider).languageCode == 'ar';
    return TextButton.icon(
      onPressed: () => changeAppLanguage(ref, isAr ? 'en' : 'ar'),
      icon: const Icon(Icons.language_rounded, size: 18),
      label: Text(isAr ? 'English' : 'العربية'),
    );
  }
}

/// Outlined social sign-in button.
class SocialButton extends StatelessWidget {
  const SocialButton({
    super.key,
    required this.label,
    required this.leading,
    required this.onPressed,
  });

  final String label;
  final Widget leading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF003B3A),
          side: const BorderSide(color: Color(0xFFE5E7E2)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          backgroundColor: AppColors.white,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            leading,
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "—— or ——" divider.
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Divider(height: 1, thickness: 1, color: Color(0xFFE5E7E2)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            context.l10n.orDivider,
            style: const TextStyle(color: Color(0xFF647773), fontSize: 14),
          ),
        ),
        const Expanded(
          child: Divider(height: 1, thickness: 1, color: Color(0xFFE5E7E2)),
        ),
      ],
    );
  }
}

/// License photo tile: shows the chosen photo, tap to pick or replace it.
class LicensePhotoUpload extends StatelessWidget {
  const LicensePhotoUpload({
    super.key,
    required this.photo,
    required this.onTap,
  });

  final File? photo;
  final VoidCallback onTap;

  /// Figma 242:122: 16 medium label, 100px #F0F6E7 box, #93B93B border.
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.photoOfLicence,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 16,
            height: 1.4,
            color: Color(0xFF171717),
          ),
        ),
        const SizedBox(height: 5),
        Material(
          color: const Color(0xFFF0F6E7),
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              height: 100,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF93B93B)),
              ),
              clipBehavior: Clip.antiAlias,
              child: photo != null
                  ? Image.file(
                      photo!,
                      fit: BoxFit.cover,
                      semanticLabel: l10n.licenseAttached,
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          'assets/figma/camera.svg',
                          width: 24,
                          height: 24,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.uploadPhoto,
                          style: const TextStyle(
                            color: AppColors.black,
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
