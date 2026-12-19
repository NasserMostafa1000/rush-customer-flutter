part of 'profile_page.dart';

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({
    required this.name,
    required this.phone,
    required this.photoUrl,
    required this.onEdit,
    this.email,
  });

  final String name;
  final String phone;
  final String? email;
  final String? photoUrl;
  final VoidCallback onEdit;

  static String maskPhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 8) return raw;
    final local = digits.startsWith('971') ? digits.substring(3) : digits;
    final tail = local.length >= 3 ? local.substring(local.length - 3) : local;
    return '+971 ** **** $tail';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        UserAvatar(name: name, url: photoUrl, size: 64),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF171717),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 4),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  maskPhone(phone),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF737373),
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              GestureDetector(
                onTap: onEdit,
                child: Text(
                  l10n.editProfile,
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
    );
  }
}

class _SavedAddressesBlock extends StatelessWidget {
  const _SavedAddressesBlock({required this.addresses});

  final List<SavedAddress> addresses;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    SavedAddress? home;
    for (final a in addresses) {
      if (a.label == AddressLabel.home) {
        home = a;
        break;
      }
    }
    home ??= addresses.isEmpty ? null : addresses.first;

    return _SectionCard(
      title: l10n.savedAddresses,
      children: [
        if (home != null)
          _LinkRow(
            title: home.label == AddressLabel.home
                ? l10n.labelHome
                : home.label == AddressLabel.work
                    ? l10n.labelWork
                    : l10n.labelOther,
            subtitle: home.address,
            icon: 'assets/figma/house.svg',
            onTap: () => context.push(RoutePaths.addresses),
          ),
        _LinkRow(
          title: l10n.addNewAddress,
          icon: 'assets/figma/plus.svg',
          onTap: () => context.push(RoutePaths.addressEdit),
        ),
      ],
    );
  }
}

/// Figma list group: 15 w600 title, then rows, 11 apart.
class _SectionCard extends StatelessWidget {
  const _SectionCard({this.title, required this.children});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Text(
            title!,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: Color(0xFF171717),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 11),
        ],
        ...children,
      ],
    );
  }
}
