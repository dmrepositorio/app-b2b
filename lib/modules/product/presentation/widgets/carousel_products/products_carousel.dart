import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_card/product_card.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_list.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:jslabs_theme/widgets/primitives/base_hoverable_text_button.dart';

class ProductsCarousel extends StatelessWidget {
  final List<Product> listProducts;
  final String? title;
  final String? subtitle;
  final Function? seeMoreAction;
  final bool isLoading;
  final double mobileInitialLeftPadding;
  final double mobileEndRightPedding;
  final double desktopInitialLeftPadding;
  final double desktopEndRightPadding;
  final double itemsSpacing;
  final int shimmerCount;
  final ScrollController? scrollController;
  final bool fromSimilar;

  const ProductsCarousel({
    super.key,
    required this.listProducts,
    this.isLoading = false,
    this.title,
    this.subtitle,
    this.seeMoreAction,
    this.mobileInitialLeftPadding = 8,
    this.mobileEndRightPedding = 8,
    this.desktopInitialLeftPadding = 22,
    this.desktopEndRightPadding = 22,
    this.itemsSpacing = 10,
    this.shimmerCount = 5,
    this.scrollController,
    this.fromSimilar = false,
  });

  @override
  Widget build(BuildContext context) {
    final ScrollController scrollControllerDefault = ScrollController();

    if (listProducts.isEmpty && !isLoading) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: MaterialTheme.isCompactScreen(context)
                ? mobileInitialLeftPadding
                : desktopInitialLeftPadding,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      SelectableText(
                        title ?? 'Produtos Similares',
                        maxLines: 1,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ],
                  ),
                  if (subtitle != null)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          subtitle!,
                          maxLines: 1,
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(fontSize: 22),
                        )
                      ],
                    ),
                ],
              ),
              if (seeMoreAction != null)
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Padding(
                    padding: MaterialTheme.isCompactScreen(context)
                        ? const EdgeInsets.only(right: 0)
                        : const EdgeInsets.only(right: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        BaseHoverableTextButton(
                          text: 'Ver mais',
                          onPressed: () => seeMoreAction!.call(),
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        )
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const Gap(15),
        SizedBox(
          height: MaterialTheme.isCompactScreen(context) ? 390 : 425,
          child: Scrollbar(
            controller: scrollController ?? scrollControllerDefault,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: SingleChildScrollView(
                controller: scrollController ?? scrollControllerDefault,
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: MaterialTheme.isCompactScreen(context)
                      ? EdgeInsets.only(
                          left: mobileInitialLeftPadding,
                          right: mobileEndRightPedding,
                        )
                      : EdgeInsets.only(
                          left: desktopInitialLeftPadding,
                          right: desktopEndRightPadding,
                        ),
                  child: ProductList(
                    productCardSize: ProductCardSize.large,
                    scrollDirection: Axis.horizontal,
                    products: listProducts,
                    itemCount: listProducts.isEmpty
                        ? shimmerCount
                        : listProducts.length,
                    showShimmer: true,
                    fromSimilar: fromSimilar,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
