part of 'info_pages.dart';

/// Privacy Policy — loaded from CMS `GET /legal/customer/privacy` (AR/EN + cache).
class PrivacyPage extends ConsumerWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _RemoteLegalPage(
      audience: 'customer',
      doc: 'privacy',
      fallbackTitle: tr('Privacy Policy'),
      icon: Icons.shield_outlined,
    );
  }
}

/// Terms of Service & Disclaimer — CMS `GET /legal/customer/terms`.
class TermsPage extends ConsumerWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _RemoteLegalPage(
      audience: 'customer',
      doc: 'terms',
      fallbackTitle: tr('Terms of Service & Disclaimer'),
      icon: Icons.assignment_turned_in_outlined,
    );
  }
}
