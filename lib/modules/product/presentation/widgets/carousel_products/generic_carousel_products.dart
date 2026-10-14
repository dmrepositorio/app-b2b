import 'package:app_jspecas/modules/home/modules/content/presentation/bloc/pagination_carousel/pagination_carousel_cubit.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/bloc/pagination_carousel/pagination_carousel_state.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/widgets/utils/positioned_pagination_carousel.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/products_carousel/products_carousel_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/products_carousel/products_carousel_state.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/carousel_products/products_carousel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jslabs_theme/themes/theme.dart';

class GenericCarouselProductsWidget extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final Function? seeMoreAction;
  final int shimmerCount;
  final Function(bool isNotEmpty)? onHaveProducts;
  final bool fromSimilar;

  const GenericCarouselProductsWidget({
    super.key,
    this.title,
    this.subtitle,
    this.seeMoreAction,
    this.shimmerCount = 5,
    this.onHaveProducts,
    this.fromSimilar = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductsCarouselCubit, ProductsCarouselState>(
      builder: (context, stateCarousel) {
        return BlocProvider(
          create: (context) => PaginationCarouselCubit(context: context),
          child: BlocBuilder<PaginationCarouselCubit, PaginationCarouselState>(
            builder: (context, state) {
              final cubit = context.read<PaginationCarouselCubit>();

              if (stateCarousel is ProductsCarouselLoaded &&
                  onHaveProducts != null) {
                onHaveProducts!.call(stateCarousel.haveProducts);
              }

              return Stack(
                alignment: Alignment.center,
                children: [
                  ProductsCarousel(
                    scrollController: cubit.scrollController,
                    title: title,
                    subtitle: subtitle,
                    seeMoreAction: seeMoreAction,
                    isLoading: stateCarousel is ProductsCarouselLoading,
                    listProducts: stateCarousel is ProductsCarouselLoaded
                        ? stateCarousel.listProducts
                        : [],
                    shimmerCount: MaterialTheme.isCompactScreen(context)
                        ? shimmerCount ~/ 2
                        : shimmerCount,
                    fromSimilar: fromSimilar,
                  ),
                  if (cubit.isNextPageVisible &&
                      !MaterialTheme.isCompactScreen(context))
                    PositionedPaginationCarousel(
                      typePaginationCarousel: TypePaginationCarousel.right,
                      onLongPress: () => cubit.onLongPressToMove(
                        typeMove: TypeMove.toRight,
                      ),
                      onTap: () => cubit.onTapJumpScroll(
                        context: context,
                      ),
                    ),
                  if (cubit.isPreviusPageVisible &&
                      !MaterialTheme.isCompactScreen(context))
                    PositionedPaginationCarousel(
                      typePaginationCarousel: TypePaginationCarousel.left,
                      onLongPress: () => cubit.onLongPressToMove(
                        typeMove: TypeMove.toLeft,
                      ),
                      onTap: () => cubit.onTapJumpScroll(
                        context: context,
                        nextPage: false,
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
