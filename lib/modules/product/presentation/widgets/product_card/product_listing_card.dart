import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/routes/app_router.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/modules/favorite/presentation/bloc/favorite_cubit.dart';
import 'package:app_jspecas/modules/favorite/presentation/bloc/favorite_state.dart';
import 'package:app_jspecas/modules/favorite/presentation/widgets/favorite_button.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/product/data/models/product_model.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_card/chip_promotion.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_card/product_applications_dialog.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_table_add_button.dart';
import 'package:brasil_fields/brasil_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:jslabs_theme/widgets/primitives/base_card.dart';
import 'package:jslabs_theme/widgets/primitives/base_image_display.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class ProductListingCard extends StatefulWidget {
  final ProductListing product;
  final bool isLoadingPrice;

  const ProductListingCard({
    super.key,
    required this.product,
    this.isLoadingPrice = false,
  });

  @override
  State<ProductListingCard> createState() => _ProductListingCardState();
}

class _ProductListingCardState extends State<ProductListingCard> {
  ProductListing get product => widget.product;

  bool isFavorite = false;
  late final FavoriteCubit _favoriteCubit;

  @override
  void initState() {
    _favoriteCubit = context.read<FavoriteCubit>();
    isFavorite = _favoriteCubit.isProductInWishList(
      productId: widget.product.id,
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        final router = GoRouter.of(context);
        router.pushRoute(
          AppRoutes.productDetails,
          pathParameters: {
            'id': widget.product.id,
          },
        );
      },
      child: Padding(
        padding: widget.product.promotion != null &&
                widget.product.promotion!.isEmptyPromotion
            ? const EdgeInsets.only(top: 16)
            : const EdgeInsets.all(0),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            widget.product.promotion != null &&
                    widget.product.promotion!.isEmptyPromotion
                ? const Positioned(
                    top: -26,
                    left: 0,
                    child: ChipPromotion(),
                  )
                : SizedBox.fromSize(
                    size: const Size(0, 33),
                  ),
            BaseCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: BaseImageDisplay(
                          imageUrl: product.images.firstOrNull?.url,
                        ),
                      ),
                      const Gap(8),
                      Expanded(
                        flex: 4,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              maxLines: 2,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                            ),
                            RichText(
                              text: TextSpan(
                                style: const TextStyle(height: 1),
                                children: [
                                  TextSpan(
                                    text: 'Marca: ',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          fontSize: 13,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .secondaryContainer,
                                        ),
                                  ),
                                  TextSpan(
                                    text: product.brand.description,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          fontSize: 13,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            if (product.partNumber != null)
                              RichText(
                                text: TextSpan(
                                  style: const TextStyle(height: 1),
                                  children: [
                                    TextSpan(
                                      text: 'Part Number: ',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontSize: 13,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .secondaryContainer,
                                          ),
                                    ),
                                    TextSpan(
                                      text: product.partNumber!.toString(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontSize: 13,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            RichText(
                              text: TextSpan(
                                text: 'Estoque Geral: ',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      fontSize: 13,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondaryContainer,
                                    ),
                                children: [
                                  TextSpan(
                                    text: '${product.stock}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                  if (product.supplierReference != null) ...[
                    const Gap(8),
                    RichText(
                      text: TextSpan(
                        // style: TextStyle(height: 1),
                        children: [
                          TextSpan(
                            text: 'Ref. do Fornecedor: ',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontSize: 13,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondaryContainer,
                                    ),
                          ),
                          TextSpan(
                            text: product.supplierReference!.toString(),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  fontSize: 13,
                                  color:
                                      Theme.of(context).colorScheme.onSurface,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (product.application.isNotEmpty)
                    ListTile(
                      onTap: () {
                        ProductApplicationsDialog.show(
                          context,
                          application: product.application,
                        );
                      },
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const Gap(4),
                          SelectableText(
                            'Aplicações: ',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  fontSize: 13,
                                  color:
                                      Theme.of(context).colorScheme.onSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          Expanded(
                            child: Text(
                              product.application,
                              maxLines: 1,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    overflow: TextOverflow.ellipsis,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .secondaryContainer,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (getIt<OrderWalletCubit>().hasValidActiveOrder) ...[
                    if (product.price == null ||
                        ((product.price?.negotiationPrice ?? 0) > 0)) ...[
                      const Divider(),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (widget.isLoadingPrice ||
                              product.price == null) ...[
                            LoadingAnimationWidget.horizontalRotatingDots(
                              color: MaterialTheme.lime500.value,
                              size: 36,
                            ),
                            const Spacer(),
                          ] else
                            Expanded(
                              child: Row(
                                children: [
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (product.price!.hasDiscount &&
                                          product.promotion != null)
                                        Row(
                                          children: [
                                            Text(
                                              'DE: ${UtilBrasilFields.obterReal(
                                                product.price!.basePrice!
                                                    .toDouble(),
                                                moeda: true,
                                              )}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    fontSize: 14,
                                                    decoration: TextDecoration
                                                        .lineThrough,
                                                    fontWeight: FontWeight.w400,
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .surfaceContainerHigh,
                                                  ),
                                            ),
                                            const Gap(10),
                                            Chip(
                                              backgroundColor:
                                                  MaterialTheme.lime500.value,
                                              side: const BorderSide(
                                                color: Colors.transparent,
                                              ),
                                              labelPadding:
                                                  const EdgeInsets.fromLTRB(
                                                      4, 0, 0, 0),
                                              avatar: Icon(
                                                Icons.arrow_downward_rounded,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onPrimary,
                                              ),
                                              label: Text(
                                                '${product.price!.discountPercent}%',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      height: 1.2,
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onPrimary,
                                                    ),
                                              ),
                                            )
                                          ],
                                        ),
                                      Text(
                                        UtilBrasilFields.obterReal(
                                          product.price!.negotiationPrice!
                                              .toDouble(),
                                          moeda: true,
                                        ),
                                        // product.price!.description,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              fontSize: 26,
                                              fontWeight: FontWeight.w700,
                                              color:
                                                  MaterialTheme.lime500.value,
                                            ),
                                      ),
                                      if (product.price?.description != null)
                                        Text(
                                          product.price!.description!,
                                          // product.price!.description,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onSurface,
                                              ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          if (product.storages.isNotEmpty)
                            ProductTableAddButton(
                              product: product,
                              fromListing: true,
                            ),
                        ],
                      ),
                    ],
                  ],
                ],
              ),
            ),
            Positioned(
              top: 10,
              left: 10,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  BlocBuilder<FavoriteCubit, FavoriteState>(
                    builder: (context, state) {
                      return FavoriteButton(
                        isFavorite: isFavorite,
                        onPressed: () {
                          _favoriteCubit.addProductToWishList(
                            product: ProductModel.fromProductListing(
                              productListing: product,
                            ),
                          );
                          setState(() {
                            isFavorite = !isFavorite;
                          });
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
