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
      backgroundColor: const Color(0xFFF8FBF7),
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
          final privacy = doc == 'privacy';
          final title = content.title.isEmpty ? fallbackTitle : content.title;
          return RefreshIndicator(
            onRefresh: () async {
              final prefs = ref.read(sharedPreferencesProvider);
              final key = 'legal_doc:$audience:$doc';
              await prefs.remove(key);
              await prefs.remove('$key:exp');
              ref.invalidate(legalDocumentProvider(query));
              await ref.read(legalDocumentProvider(query).future);
            },
            child: Stack(
              children: [
                if (!privacy)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 100,
                    child: SvgPicture.asset(
                      'assets/figma/bottom_wave.svg',
                      fit: BoxFit.fill,
                    ),
                  ),
                ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    privacy ? 14 : 18,
                    top + 8 < 43 ? 43 : top + 8,
                    privacy ? 14 : 18,
                    40,
                  ),
                  children: [
                    _LegalNav(
                      title: privacy ? l10n.privacyPolicy : l10n.helpSupport,
                    ),
                    if (privacy) ...[
                      const SizedBox(height: 4),
                      const Center(child: _PrivacyArt()),
                      const SizedBox(height: 6),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF062509),
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                        ),
                      ),
                      if (content.notice.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          content.notice,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF595E64),
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      for (final (i, s) in content.sections.indexed) ...[
                        _LegalSectionCard(
                          title: s.title,
                          body: s.body,
                          icon: _privacyIcons[i % _privacyIcons.length],
                        ),
                        const SizedBox(height: 7),
                      ],
                      const SizedBox(height: 15),
                      Container(
                        padding: const EdgeInsets.fromLTRB(17, 13, 17, 13),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F8E9),
                          borderRadius: BorderRadius.circular(19),
                        ),
                        child: Row(
                          children: [
                            SvgPicture.asset(
                              'assets/figma/p_info.svg',
                              width: 20,
                              height: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                l10n.privacyAgreeNotice,
                                style: const TextStyle(
                                  color: Color(0xFF343C37),
                                  fontSize: 12,
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: const TextStyle(
                                color: Color(0xFF101A15),
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                height: 1.35,
                              ),
                            ),
                          ),
                          Image.asset(
                            'assets/figma/terms_art.png',
                            width: 128,
                            height: 100,
                            fit: BoxFit.contain,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (content.noticeLabel.isNotEmpty)
                        Text(
                          content.noticeLabel,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                      if (content.notice.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          content.notice,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      for (final s in content.sections) ...[
                        Text(
                          s.title,
                          style: const TextStyle(
                            color: AppColors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            height: 1.6,
                          ),
                        ),
                        Text(
                          s.body,
                          style: const TextStyle(
                            color: Color(0xFF4F4F4F),
                            fontSize: 16,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 25),
                      ],
                    ],
                    if (content.footerTitle.isNotEmpty)
                      Text(
                        content.footerTitle,
                        textAlign: privacy ? TextAlign.center : TextAlign.start,
                        style: privacy
                            ? const TextStyle(
                                color: Color(0xFF666666),
                                fontSize: 12.4,
                              )
                            : const TextStyle(
                                color: AppColors.black,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                height: 1.6,
                              ),
                      ),
                    if (content.footerTagline.isNotEmpty)
                      Text(
                        content.footerTagline,
                        textAlign: privacy ? TextAlign.center : TextAlign.start,
                        style: TextStyle(
                          color: privacy
                              ? const Color(0xFF666666)
                              : const Color(0xFF4F4F4F),
                          fontSize: privacy ? 12.4 : 16,
                          height: 1.6,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

const _privacyIcons = [
  'assets/figma/p_shield.svg',
  'assets/figma/p_layers.svg',
  'assets/figma/p_lock.svg',
  'assets/figma/p_users.svg',
  'assets/figma/p_cookie.svg',
];

/// Figma legal nav: 35px white back, 16 title, support + bell.
class _LegalNav extends StatelessWidget {
  const _LegalNav({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        FigmaRoundIcon(
          asset: FigmaIcons.arrowLeft,
          size: 35,
          flipInRtl: true,
          onTap: () => context.canPop()
              ? context.pop()
              : context.go(RoutePaths.settings),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Color(0xFF062509),
              fontSize: 16,
              height: 1.35,
            ),
          ),
        ),
        const FigmaHeaderActions(),
      ],
    );
  }
}

/// Figma privacy illustration (161:2697): 251.8×132.6 crop.
class _PrivacyArt extends StatelessWidget {
  const _PrivacyArt();

  @override
  Widget build(BuildContext context) {
    const w = 251.8;
    const h = 132.6;
    return ClipRect(
      child: SizedBox(
        width: w,
        height: h,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -0.2636 * w,
              top: -0.6793 * h,
              width: 1.5491 * w,
              height: 6.3655 * h,
              child: Image.asset(
                'assets/figma/privacy_art.png',
                fit: BoxFit.fill,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Figma privacy topic (161:2687): white, radius 20, 43px icon tile,
/// 14.5 bold title, 11.1 grey body, 17px chevron; tap to expand.
class _LegalSectionCard extends StatefulWidget {
  const _LegalSectionCard({
    required this.title,
    required this.body,
    required this.icon,
  });

  final String title;
  final String body;
  final String icon;

  @override
  State<_LegalSectionCard> createState() => _LegalSectionCardState();
}

class _LegalSectionCardState extends State<_LegalSectionCard> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFE9EEE4), width: 0.8),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => setState(() => _open = !_open),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(11, 9, 14, 9),
          child: Row(
            children: [
              Container(
                width: 43,
                height: 43,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F8E9),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: SvgPicture.asset(widget.icon, width: 30, height: 30),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        color: Color(0xFF062509),
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.body,
                      maxLines: _open ? null : 2,
                      overflow:
                          _open ? TextOverflow.visible : TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF595E64),
                        fontSize: 11.1,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AnimatedRotation(
                turns: _open ? 0.25 : 0,
                duration: const Duration(milliseconds: 150),
                child: Transform.flip(
                  flipX: Directionality.of(context) == TextDirection.rtl,
                  child: SvgPicture.asset(
                    'assets/figma/p_chev.svg',
                    width: 17,
                    height: 17,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
