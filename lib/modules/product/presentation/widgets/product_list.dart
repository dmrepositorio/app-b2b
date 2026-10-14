// Flutter imports:

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

// Project imports:
import 'package:jslabs_theme/widgets/responsive/responsive_builder.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_card/product_card.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_card/product_card_shimmer.dart';

class ProductList extends StatelessWidget {
  final List<Product> products;
  final int itemCount;
  final bool showShimmer;
  final ProductCardSize productCardSize;
  final double mainAxisExtent;
  final int minCount;
  final bool forceProductLoad;
  final Axis? scrollDirection;
  final bool fromSimilar;

  const ProductList({
    super.key,
    this.showShimmer = false,
    required this.products,
    required this.itemCount,
    this.productCardSize = ProductCardSize.medium,
    this.mainAxisExtent = 410,
    this.minCount = 5,
    this.forceProductLoad = false,
    this.scrollDirection,
    this.fromSimilar = false,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      mobileChild: _listViewMobileProducts(),
      desktopChild: ConstrainedBox(
        constraints: MaterialTheme.getScreenSize(context) != ScreenSize.compact
            ? BoxConstraints(
                maxWidth: (scrollDirection == Axis.horizontal
                    ? double.infinity
                    : 1400),
              )
            : const BoxConstraints(),
        child: (scrollDirection == Axis.horizontal)
            ? _listViewMobileProducts()
            : GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                itemCount: itemCount,
                shrinkWrap: true,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: Helpers.getGridCrossAxisCount(
                    context,
                    minCount: minCount,
                  ),
                  mainAxisExtent: mainAxisExtent,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                ),
                itemBuilder: (context, index) {
                  return index >= products.length
                      ? showShimmer
                          ? const ProductCardShimmer(
                              type: ProductCardShimmerType.vertical,
                            )
                          : null
                      : ProductCard(
                          product: products[index],
                          imagePreview: false,
                          forceProductLoad: forceProductLoad,
                          size: productCardSize,
                          fromSimilar: fromSimilar,
                        );
                },
              ),
      ),
    );
  }

  Widget _listViewMobileProducts() {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      scrollDirection: scrollDirection ?? Axis.vertical,
      itemCount: itemCount,
      shrinkWrap: true,
      itemBuilder: (context, index) {
        return index >= products.length
            ? showShimmer
                ? ProductCardShimmer(
                    forceWidth: scrollDirection == Axis.horizontal,
                    type: scrollDirection == Axis.horizontal
                        ? ProductCardShimmerType.vertical
                        : ProductCardShimmerType.horizontal,
                  )
                : null
            : ProductCard(
                product: products[index],
                imagePreview: false,
                forceProductLoad: forceProductLoad,
                fromSimilar: fromSimilar,
                forceWidth: scrollDirection == Axis.horizontal,
                type: scrollDirection == Axis.horizontal
                    ? ProductCardType.vertical
                    : ProductCardType.horizontal,
              );
      },
      separatorBuilder: (context, index) {
        return const Gap(16);
      },
    );
  }
}
