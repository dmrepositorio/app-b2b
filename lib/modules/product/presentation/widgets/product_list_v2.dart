import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_card/product_card_shimmer.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_card/product_listing_card.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:jslabs_theme/widgets/responsive/responsive_builder.dart';

class ProductListV2 extends StatelessWidget {
  final List<ProductListing> products;
  final int itemCount;
  final bool showShimmer;
  final Axis? scrollDirection;
  final int minCount;

  const ProductListV2({
    super.key,
    required this.products,
    this.scrollDirection,
    this.showShimmer = false,
    this.itemCount = 100,
    this.minCount = 5,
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
                  mainAxisExtent: 400,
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
                      : ProductListingCard(product: products[index]);
                },
              ),
      ),
    );
  }

  Widget _listViewMobileProducts() {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      scrollDirection: scrollDirection ?? Axis.vertical,
      itemCount: itemCount > products.length ? products.length : itemCount,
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
            : ProductListingCard(
                product: products[index],
                isLoadingPrice: !(products
                    .any((element) => element.id == products[index].id)),
              );
      },
      separatorBuilder: (context, index) {
        return const Gap(16);
      },
    );
  }
}
