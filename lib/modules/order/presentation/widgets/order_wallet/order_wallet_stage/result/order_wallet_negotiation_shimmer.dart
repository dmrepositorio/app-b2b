// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_shimmer.dart';

class OrderWaleltNegotiationShimmer extends StatelessWidget {
  final int? itemCount;

  const OrderWaleltNegotiationShimmer({
    super.key,
    this.itemCount,
  });

  @override
  Widget build(BuildContext context) {
    return MediaQuery.removePadding(
      context: context,
      removeTop: true,
      child: ListView.separated(
        itemCount: itemCount ?? 10,
        shrinkWrap: true,
        itemBuilder: (context, index) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              vertical: 8,
              horizontal: 16,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceDim,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
            child: const Row(
              children: [
                BaseShimmer(
                  height: 20,
                  width: 20,
                  borderRadius: 50,
                ),
                SizedBox(width: 16),
                Expanded(
                  child: BaseShimmer(
                    height: 15,
                    borderRadius: 8,
                  ),
                ),
              ],
            ),
          );
        },
        separatorBuilder: (context, index) {
          return const SizedBox(height: 16);
        },
      ),
    );
  }
}
