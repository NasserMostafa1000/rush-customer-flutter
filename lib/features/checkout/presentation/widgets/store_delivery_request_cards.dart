part of 'store_delivery_request_step.dart';

class _BenefitsStrip extends StatelessWidget {
  const _BenefitsStrip({required this.items});

  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7E2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final (asset, label) in items)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 20,
                  height: 20,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5FAEE),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SvgPicture.asset(asset, width: 12, height: 12),
                ),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    height: 1.35,
                    color: AppColors.black,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _OrderCounter extends StatelessWidget {
  const _OrderCounter({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: value > OrderFlowPolicy.minMultiOrders
                ? () => onChanged(value - 1)
                : null,
            icon: const Icon(Icons.remove_rounded),
          ),
          Text(
            '$value',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          IconButton(
            onPressed: value < OrderFlowPolicy.maxMultiOrders
                ? () => onChanged(value + 1)
                : null,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }
}
