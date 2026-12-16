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
                child: Text(tr('Retry')),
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
                Center(
                  child: doc == 'privacy'
                      ? Image.asset(
                          AssetPaths.privacyShield,
                          height: 150,
                          fit: BoxFit.contain,
                        )
                      : const SizedBox.shrink(),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        content.title.isEmpty ? fallbackTitle : content.title,
                        textAlign: doc == 'privacy'
                            ? TextAlign.center
                            : TextAlign.start,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.grey900,
                          height: 1.2,
                        ),
                      ),
                    ),
                    if (doc != 'privacy')
                      Image.asset(AssetPaths.termsClipboard, height: 96),
                  ],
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
                  if (doc == 'privacy') ...[
                    _LegalSectionCard(title: section.title, body: section.body),
                    const SizedBox(height: 10),
                  ] else ...[
                    Text(
                      section.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: AppColors.grey900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      section.body,
                      style: const TextStyle(
                        color: AppColors.grey600,
                        height: 1.45,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                ],
                if (doc == 'privacy') ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.verified_user_rounded,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.privacyAgreeNotice,
                            style: const TextStyle(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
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
                      color: AppColors.black,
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

class _LegalSectionCard extends StatefulWidget {
  const _LegalSectionCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  State<_LegalSectionCard> createState() => _LegalSectionCardState();
}

class _LegalSectionCardState extends State<_LegalSectionCard> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() => _open = !_open),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.grey200),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shield_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppColors.grey900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.body,
                      maxLines: _open ? null : 2,
                      overflow:
                          _open ? TextOverflow.visible : TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.grey600,
                        height: 1.4,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                _open
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.chevron_right_rounded,
                color: AppColors.grey400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
