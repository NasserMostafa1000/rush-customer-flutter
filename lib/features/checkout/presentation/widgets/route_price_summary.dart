part of 'delivery_route_steps.dart';

extension _RoutePriceSummary on RouteStep {
  List<Widget> _priceSummary(
    BuildContext context,
    OrderDraft draft,
    PriceBreakdown price,
  ) {
    final l10n = context.l10n;
    return [
      const SizedBox(height: 20),
      RushCard(
        color: AppColors.primarySoft,
        borderColor: AppColors.primary.withValues(alpha: 0.25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.confirmYourRoute,
              style: context.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              draft.isShopping
                  ? '${l10n.svcShoppingTitle} · ${l10n.confirmRouteSubtitle}'
                  : l10n.confirmRouteSubtitle,
              style: context.textTheme.bodySmall?.copyWith(
                color: AppColors.grey500,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.distanceKm(Formatters.km(price.distanceKm)),
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      Text(
                        l10n.routeDistance,
                        style: context.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        l10n.minutesShort(
                          '${price.estimatedDeliveryMinutes}',
                        ),
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      Text(
                        l10n.estimatedTime,
                        style: context.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (draft.isShopping) ...[
              const SizedBox(height: 14),
              if (price.orderValue > 0)
                _PriceLine(
                  label: l10n.orderValueEstimated,
                  value: context.money(price.orderValue),
                ),
              _PriceLine(
                label: l10n.personalShoppingServices,
                value: context.money(price.deliveryFee),
              ),
              const Divider(height: 20),
              _PriceLine(
                label: l10n.totalToPay,
                value: context.money(price.total),
                bold: true,
                emphasize: true,
              ),
            ] else ...[
              const SizedBox(height: 12),
              Text(
                l10n.routePricingHint(
                  l10n.pricePerKmRate(context.money(price.perKmRate)),
                  context.money(price.appCommission),
                ),
                style: context.textTheme.bodySmall?.copyWith(
                  color: AppColors.grey600,
                  height: 1.35,
                ),
              ),
              if (price.minOrderFee > 0) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.minOrderFeeHint(context.money(price.minOrderFee)),
                  style: context.textTheme.bodySmall?.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              if (price.minOrderFee > 0)
                _PriceLine(
                  label: l10n.minOrderFeeLabel,
                  value: context.money(price.minOrderFee),
                ),
              if (price.rushFee > 0)
                _PriceLine(
                  label: l10n.rushFeeLabel,
                  value: context.money(price.rushFee),
                ),
              _PriceLine(
                label: l10n.distanceCharge(
                  context.money(price.perKmRate),
                  Formatters.km(price.distanceKm),
                ),
                value: context.money(price.distanceFee),
              ),
              if (price.vehicleFee > 0)
                _PriceLine(
                  label: l10n.vehicleSurcharge,
                  value: context.money(price.vehicleFee),
                ),
              _PriceLine(
                label: l10n.appCommissionFixed(
                  context.money(price.appCommission),
                ),
                value: context.money(price.appCommission),
                emphasize: true,
              ),
              const Divider(height: 20),
              _PriceLine(
                label: l10n.totalToPay,
                value: context.money(price.deliveryFee),
                bold: true,
              ),
            ],
          ],
        ),
      ),
    ];
  }
}
