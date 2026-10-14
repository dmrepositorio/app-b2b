// Flutter imports:
import 'package:flutter/material.dart';
import 'package:jslabs_theme/widgets/primitives/base_circular_loading_indicator.dart';

// Project imports:
import 'package:jslabs_theme/widgets/responsive/responsive_builder.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_card/product_card_shimmer.dart';

class ProductListShimmer extends StatelessWidget {
  final int? itemCount;
  final bool topPadding;
  const ProductListShimmer({
    super.key,
    this.itemCount,
    this.topPadding = true,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      mobileChild: Padding(
        padding: EdgeInsets.only(top: topPadding ? 16 : 0),
        child: ListView.separated(
          itemCount: itemCount ?? 10,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            return const ProductCardShimmer(
              type: ProductCardShimmerType.horizontal,
            );
          },
          separatorBuilder: (context, index) {
            return const SizedBox(height: 16);
          },
        ),
      ),
      desktopChild: Padding(
        padding: EdgeInsets.only(
          top: topPadding ? 16 : 0,
        ),
        child: const BaseCircularLoadingIndicator(),
      ),
    );
  }
}
