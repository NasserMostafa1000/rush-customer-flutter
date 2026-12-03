part of 'info_pages.dart';

class _RemoteLegalPage extends ConsumerWidget {
  const _RemoteLegalPage({
    required this.audience,
    required this.doc,
    required this.fallbackTitle,
    required this.icon,
  });

  final String audience;
  final String doc;
  final String fallbackTitle;
  final IconData icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final unread = ref.watch(unreadNotificationsCountProvider);
    final locale = ref.watch(localeProvider);
    final top = MediaQuery.paddingOf(context).top;
    final query = LegalDocQuery(audience: audience, doc: doc);
    final async = ref.watch(legalDocumentProvider(query));

    return Scaffold(
      backgroundColor: RushPageChrome.bg,
      body: async.when(
        loading: () => ListView(
          padding: EdgeInsets.fromLTRB(20, top + 8, 20, 40),
          children: [
            RushPageChrome(
              title: doc == 'privacy' ? l10n.privacyPolicy : l10n.helpSupport,
              unread: unread,
            ),
            const SizedBox(height: 48),
            const Center(child: CircularProgressIndicator()),
          ],
        ),
        error: (e, _) => ListView(
          padding: EdgeInsets.fromLTRB(20, top + 8, 20, 40),
          children: [
            RushPageChrome(
              title: doc == 'privacy' ? l10n.privacyPolicy : l10n.helpSupport,
              unread: unread,
            ),
            const SizedBox(height: 24),
            Text('$e', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Center(
              child: FilledButton(
                onPressed: () => ref.invalidate(legalDocumentProvider(query)),
                child: const Text('Retry'),
              ),
            ),
          ],
        ),
        data: (legal) {
          final content = legal.forLanguage(locale.languageCode);
          return RefreshIndicator(
            onRefresh: () async {
              final prefs = ref.read(sharedPreferencesProvider);
              final key = 'legal_doc:$audience:$doc';
              await prefs.remove(key);
              await prefs.remove('$key:exp');
              ref.invalidate(legalDocumentProvider(query));
              await ref.read(legalDocumentProvider(query).future);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(20, top + 8, 20, 40),
              children: [
                RushPageChrome(
                  title:
                      doc == 'privacy' ? l10n.privacyPolicy : l10n.helpSupport,
                  subtitle:
                      content.title.isEmpty ? fallbackTitle : content.title,
                  unread: unread,
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Icon(
                    icon,
                    size: 64,
                    color: AppColors.primary.withValues(alpha: 0.85),
                  ),
                ),
                Text(
                  content.title.isEmpty ? fallbackTitle : content.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.grey900,
                    height: 1.2,
                  ),
                ),
                if (content.noticeLabel.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    content.noticeLabel,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ],
                if (content.notice.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    content.notice,
                    style: const TextStyle(
                      color: AppColors.grey600,
                      height: 1.4,
                      fontSize: 13,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                for (final section in content.sections) ...[
                  Text(
                    section.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: AppColors.grey900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    section.body,
                    style: const TextStyle(
                      color: AppColors.grey600,
                      height: 1.45,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (content.footerTitle.isNotEmpty)
                  Text(
                    content.footerTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                if (content.footerTagline.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    content.footerTagline,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.grey400,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
