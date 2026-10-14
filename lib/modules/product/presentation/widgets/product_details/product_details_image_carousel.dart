// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

// Project imports:
import 'package:app_jspecas/core/routes/app_router.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_image.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/product_details/product_details_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/product_details/product_details_states.dart';

class ProductDetailsImageCarousel extends StatelessWidget {
  final List<ProductImage> productImages;

  const ProductDetailsImageCarousel({
    super.key,
    required this.productImages,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final cubit = context.read<ProductDetailsCubit>();
    //TODO: implement image zoom and details modal
    return SizedBox(
      width: media.size.width,
      child: Column(
        children: [
          productImages.isEmpty
              ? Container(
                  height: 240,
                  width: 280,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceDim,
                    borderRadius: const BorderRadius.all(Radius.circular(8)),
                    border: Border.fromBorderSide(
                      BorderSide(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.hide_image_outlined,
                        size: 40,
                        weight: 1,
                        color: Theme.of(context)
                            .colorScheme
                            .onSecondaryFixedVariant,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Nenhuma imagem disponível',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSecondaryFixedVariant,
                            ),
                      ),
                    ],
                  ),
                )
              : CarouselSlider(
                  options: CarouselOptions(
                    scrollPhysics: const BouncingScrollPhysics(),
                    enableInfiniteScroll: false,
                    enlargeCenterPage: true,
                    initialPage: 0,
                    viewportFraction: 1,
                    height: 400,
                    onPageChanged: (index, reason) {
                      cubit.changeImageCarousel(index: index);
                    },
                  ),
                  carouselController: cubit.carouselController,
                  items: productImages.map((e) {
                    return ImageCarouselItem(
                      image: "${e.url}",
                      height: 400,
                      width: media.size.width,
                      onTap: () {
                        final router = GoRouter.of(context);

                        router.pushRoute(
                          AppRoutes.productImageDetails,
                          pathParameters: {'id': cubit.product!.id.toString()},
                          extra: {
                            'product': cubit.product,
                            'imageIndex': productImages.indexOf(e),
                          },
                        );
                      },
                    );
                  }).toList(),
                ),
          const SizedBox(height: 14),
          BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
            builder: (context, state) {
              if (state is ProductDetailsInitial) {
                return ImageCarouselIndicator(
                  itemIndex: 0,
                  length: productImages.length,
                  dotSize: 12,
                  spacing: 5,
                );
              }

              if (state is ProductDetailsChanged && productImages.isNotEmpty) {
                return ImageCarouselIndicator(
                  itemIndex: state.imageCarouselIndex,
                  length: productImages.length,
                  dotSize: 12,
                  spacing: 5,
                );
              }
              return ImageCarouselIndicator(
                itemIndex: 0,
                length: productImages.length,
                dotSize: 12,
                spacing: 5,
              );
            },
          ),
        ],
      ),
    );
  }
}

class ImageCarouselItem extends StatelessWidget {
  final String image;
  final double? width;
  final double? height;
  final int quantity;
  final BoxFit? fit;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;
  final AlignmentGeometry? alignment;

  const ImageCarouselItem({
    super.key,
    required this.image,
    this.width = 80,
    this.height,
    this.onTap,
    this.fit,
    this.quantity = 0,
    this.borderRadius,
    this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: borderRadius ?? BorderRadius.circular(8),
          child: GestureDetector(
            onTap: onTap,
            child: Hero(
              tag: image,
              child: CachedNetworkImage(
                imageUrl: image,
                width: width,
                height: height,
                fit: fit ?? BoxFit.cover,
                alignment: Alignment.center,
                errorWidget: (context, url, error) {
                  return Container(
                    height: 240,
                    width: 240,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceDim,
                      borderRadius: const BorderRadius.all(Radius.circular(8)),
                      border: Border.fromBorderSide(
                        BorderSide(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.hide_image_outlined,
                          size: 40,
                          weight: 1,
                          color: Theme.of(context)
                              .colorScheme
                              .onSecondaryFixedVariant,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          error is! SocketException
                              ? 'Sem conexão com a internet'
                              : Helpers.mapSocketExceptionToMessage(error),
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSecondaryFixedVariant,
                                  ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        if (quantity != 0)
          Positioned(
            bottom: -10,
            right: -5,
            child: Container(
              height: height,
              width: width,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(25)),
                border: Border.all(
                    color: Theme.of(context).colorScheme.primary, width: 2),
                color: Theme.of(context).colorScheme.surface,
              ),
              child: Center(
                child: Text(
                  '$quantity',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ),
            ),
          )
      ],
    );
  }
}

class ImageCarouselIndicator extends StatelessWidget {
  final int itemIndex;
  final int length;
  final double dotSize;
  final double spacing;

  const ImageCarouselIndicator({
    super.key,
    required this.itemIndex,
    required this.length,
    this.dotSize = 16.0,
    this.spacing = 8,
  });
  @override
  Widget build(BuildContext context) {
    if (length > 10 && MaterialTheme.isCompactScreen(context)) {
      return const SizedBox.shrink();
    }

    if (length > 0 &&
        !itemIndex.isNaN &&
        itemIndex.isFinite &&
        itemIndex >= 0) {
      return Align(
        alignment: Alignment.center,
        child: AnimatedSmoothIndicator(
          activeIndex: itemIndex,
          count: length,
          effect: WormEffect(
            activeDotColor: Theme.of(context).colorScheme.primary,
            dotColor: Theme.of(context).colorScheme.outline,
            dotHeight: dotSize,
            dotWidth: dotSize,
            spacing: spacing,
          ),
        ),
      );
    } else {
      return const SizedBox.shrink();
    }
  }
}

class ImageCarouselIndicatorWrap extends StatelessWidget {
  final int itemIndex;
  final int length;
  final double dotSize;
  final double spacing;

  const ImageCarouselIndicatorWrap({
    super.key,
    required this.itemIndex,
    required this.length,
    this.dotSize = 16.0,
    this.spacing = 4.0,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final List<Widget> dots = List.generate(
            length,
            (index) {
              final isActive = index == itemIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.bounceInOut,
                width: dotSize,
                height: dotSize,
                margin: EdgeInsets.only(right: spacing),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outline,
                ),
              );
            },
          );

          return Wrap(
            alignment: WrapAlignment.center,
            spacing: spacing,
            runSpacing: 8,
            children: dots,
          );
        },
      ),
    );
  }
}
