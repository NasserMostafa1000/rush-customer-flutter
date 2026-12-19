part of 'orders_page.dart';

class _Seg extends StatelessWidget {
  const _Seg({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(64),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(64),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 16,
              height: 1.4,
              color:
                  selected ? const Color(0xFF171717) : const Color(0xFF737373),
            ),
          ),
        ),
      ),
    );
  }
}

class _SignedOutEmpty extends StatelessWidget {
  const _SignedOutEmpty({required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
      children: [
        const SizedBox(height: 48),
        Center(
          child: Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFFF5FAEE),
              shape: BoxShape.circle,
            ),
            child: SvgPicture.asset(
              'assets/figma/package_open.svg',
              width: 34,
              height: 34,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.signInRequired,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.grey900,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.noOrdersBody,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.grey500, height: 1.4),
        ),
        const SizedBox(height: 24),
        PrimaryButton(label: l10n.signIn, onPressed: onSignIn),
      ],
    );
  }
}

class _OrdersList extends ConsumerWidget {
  const _OrdersList({
    required this.scope,
    required this.search,
    this.tip,
  });

  final OrderScope scope;
  final String search;
  final String? tip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final query = (scope: scope, search: search);
    final orders = ref.watch(ordersListProvider(query));

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async => ref.refresh(ordersListProvider(query).future),
      child: AsyncValueView<List<DeliveryOrder>>(
        value: orders,
        onRetry: () => ref.invalidate(ordersListProvider(query)),
        data: (list) {
          if (list.isEmpty) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 54, 20, 120),
              children: [
                Center(
                  child: Container(
                    width: 72,
                    height: 72,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF5FAEE),
                      shape: BoxShape.circle,
                    ),
                    child: SvgPicture.asset(
                      'assets/figma/package_open.svg',
                      width: 34,
                      height: 34,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  l10n.noOrders,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF171717),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  l10n.noOrdersBody,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF737373),
                    height: 1.4,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 54),
                _InfoBanner(text: l10n.ordersEmptyTip),
                if (scope == OrderScope.active) ...[
                  const SizedBox(height: 28),
                  PrimaryButton(
                    label: l10n.sendFirstPackage,
                    onPressed: () => context.go(RoutePaths.home),
                  ),
                ],
              ],
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
            itemCount: list.length + (tip != null ? 1 : 0),
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              if (tip != null && i == list.length) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: _InfoBanner(text: tip!),
                );
              }
              final order = list[i];
              return OrderCard(
                order: order,
                onTap: () => context.push(RoutePaths.orderDetailPath(order.id)),
                onTrack: order.status.isActive
                    ? () => context.push(RoutePaths.trackingPath(order.id))
                    : null,
              );
            },
          );
        },
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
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
              text,
              style: const TextStyle(
                color: Color(0xFF245501),
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
