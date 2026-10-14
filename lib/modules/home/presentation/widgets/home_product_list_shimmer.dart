// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:app_jspecas/modules/product/presentation/widgets/product_card/product_card_shimmer.dart';

class HomeProductListShimmer extends StatelessWidget {
  final int itemCount;

  const HomeProductListShimmer({
    super.key,
    required this.itemCount,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: itemCount,
        shrinkWrap: true,
        itemBuilder: (context, index) {
          return const ProductCardShimmer(
            type: ProductCardShimmerType.vertical,
          );
        },
        separatorBuilder: (context, index) {
          return const SizedBox(width: 28);
        },
      ),
    );
  }
}
