// Flutter imports:
import 'dart:async';

import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/favorite/presentation/bloc/favorite_cubit.dart';
import 'package:app_jspecas/modules/favorite/presentation/bloc/favorite_state.dart';
import 'package:app_jspecas/modules/favorite/presentation/widgets/favorite_button.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_card/chip_promotion.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_card/product_applications_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Package imports:
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:jslabs_theme/themes/theme.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_image_display.dart';
import 'package:jslabs_theme/widgets/responsive/responsive_builder.dart';
import 'package:app_jspecas/core/routes/app_router.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_price_info.dart';

enum ProductCardType {
  horizontal,
  vertical,
}

enum ProductCardSize {
  small,
  medium,
  large,
}

class ProductCard extends StatefulWidget {
  final Product product;
  final VoidCallback? onTap;
  final VoidCallback? onPriceChange;
  final VoidCallback? onInfoTap;
  final int? quantity;
  final ProductCardType type;
  final bool showQuantity;
  final ProductCardSize size;
  final bool hasCustomPrice;
  final bool imagePreview;
  final bool forceProductLoad;
  final bool forceWidth;
  final bool fromSimilar;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onPriceChange,
    this.onInfoTap,
    this.quantity,
    this.showQuantity = true,
    this.type = ProductCardType.horizontal,
    this.size = ProductCardSize.medium,
    this.hasCustomPrice = false,
    this.imagePreview = true,
    this.forceProductLoad = false,
    this.forceWidth = false,
    this.fromSimilar = false,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool isHovering = false;
  bool didClickWhileHovering = false;
  Timer? _timer;

  late final FavoriteCubit _favoriteCubit;

  void _pushProductDetails(BuildContext context) {
    final router = GoRouter.of(context);

    final pathParams = {
      'id': widget.product.realId,
    };
    final extra = {
      'reloadPdp': true,
    };

    if (widget.fromSimilar) {
      if (widget.forceProductLoad) {
        router.pushRouteReplacement(
          AppRoutes.productDetails,
          pathParameters: pathParams,
          extra: extra,
        );
        return;
      }

      router.pushRouteReplacement(
        AppRoutes.productDetails,
        pathParameters: pathParams,
        extra: extra,
      );
    } else {
      if (widget.forceProductLoad) {
        router.pushRoute(
          AppRoutes.productDetails,
          pathParameters: pathParams,
        );
        return;
      }

      router.pushRoute(
        AppRoutes.productDetails,
        pathParameters: pathParams,
      );
    }
  }

  bool isFavorite = false;

  @override
  void initState() {
    _favoriteCubit = getIt<FavoriteCubit>();

    isFavorite = _favoriteCubit.isProductInWishList(
      productId: widget.product.realId,
    );

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      mobileChild: GestureDetector(
        onTap: widget.onTap ??
            () {
              _pushProductDetails(context);
            },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: EdgeInsets.all(
                  widget.size == ProductCardSize.small ? 12 : 16),
              width: widget.type == ProductCardType.vertical
                  ? 240
                  : double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
              child: Flex(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: widget.type == ProductCardType.horizontal
                    ? MainAxisAlignment.spaceBetween
                    : MainAxisAlignment.start,
                direction: widget.type == ProductCardType.horizontal
                    ? Axis.horizontal
                    : Axis.vertical,
                children: [
                  widget.product.images == null ||
                          widget.product.images!.isEmpty
                      ? Container(
                          height:
                              widget.size == ProductCardSize.small ? 90 : 100,
                          width: widget.size == ProductCardSize.small
                              ? widget.forceWidth
                                  ? 200
                                  : 120
                              : widget.forceWidth
                                  ? 200
                                  : 150,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surfaceDim,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              Icons.hide_image_outlined,
                              size: 40,
                              weight: 1,
                              color: Theme.of(context).colorScheme.outline,
                            ),
                          ),
                        )
                      : IgnorePointer(
                          ignoring: !widget.imagePreview,
                          child: BaseImageDisplay(
                            height:
                                widget.size == ProductCardSize.small ? 90 : 100,
                            width: widget.size == ProductCardSize.small
                                ? widget.forceWidth
                                    ? 200
                                    : 120
                                : widget.forceWidth
                                    ? 200
                                    : 150,
                            imageUrls: widget.product.images
                                ?.map((e) => e.url!)
                                .toList(),
                          ),
                        ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        widget.type == ProductCardType.vertical
                            ? const SizedBox(height: 6)
                            : const SizedBox.shrink(),
                        Text(
                          widget.product.name ?? 'Nome não disponível',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: widget.size == ProductCardSize.small
                                    ? 14
                                    : 16,
                              ),
                        ),
                        widget.type == ProductCardType.horizontal
                            ? const SizedBox(height: 4)
                            : const SizedBox.shrink(),
                        Text(
                          widget.product.brand != null
                              ? 'Marca: ${widget.product.brand!.description?.toUpperCase()}'
                              : 'Marca não disponível',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                fontSize: widget.size == ProductCardSize.small
                                    ? 12
                                    : 15,
                              ),
                        ),
                        widget.type == ProductCardType.horizontal
                            ? const SizedBox(height: 4)
                            : const SizedBox.shrink(),
                        Text(
                          widget.product.supplierReference != null
                              ? 'Ref. Forn: ${widget.product.supplierReference}'
                              : 'Referência fornecedor não disponível',
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                fontSize: widget.size == ProductCardSize.small
                                    ? 12
                                    : 14,
                              ),
                        ),
                        Material(
                          type: MaterialType.transparency,
                          child: ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            onTap: widget.product.applications != null
                                ? () async {
                                    await ProductApplicationsDialog.show(
                                      context,
                                      application: widget.product.applications!,
                                    );
                                  }
                                : null,
                            contentPadding: EdgeInsets.zero,
                            title: Row(
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  size: 16,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const Gap(6),
                                Text(
                                  'Aplicações:',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        fontSize: 15,
                                        height: 0.8,
                                      ),
                                ),
                              ],
                            ),
                            subtitle: Text(
                              widget.product.applications ?? 'Não disponível',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    fontSize: 14,
                                  ),
                            ),
                          ),
                        ),
                        if (widget.showQuantity) ...[
                          const Gap(6),
                          RichText(
                            text: TextSpan(
                              text: 'Estoque disponível: ',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Colors.black,
                                    fontSize:
                                        widget.size == ProductCardSize.small
                                            ? 12
                                            : 14,
                                  ),
                              children: [
                                TextSpan(
                                  text: '${widget.product.availableStorage}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                        fontSize:
                                            widget.size == ProductCardSize.small
                                                ? 12
                                                : 14,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        widget.type == ProductCardType.horizontal
                            ? const SizedBox(height: 6)
                            : const SizedBox.shrink(),
                        InkWell(
                          onTap: widget.onPriceChange,
                          borderRadius: BorderRadius.circular(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (widget.product.origin == ProductOrigin.fraga)
                                const SizedBox.shrink()
                              else if ((getIt<OrderWalletCubit>()
                                      .hasValidActiveOrder &&
                                  (widget.product.price?.negotiationPrice !=
                                          null &&
                                      widget.product.price?.negotiationPrice !=
                                          0))) ...[
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ProductPriceInfo(
                                      isProductCard: true,
                                      price: widget
                                          .product.price?.negotiationPrice,
                                      productPrice: widget.product.price!,
                                      hasPromotion:
                                          widget.product.promotion != null,
                                    ),
                                    if (widget.onPriceChange != null) ...[
                                      const Gap(6),
                                      Icon(
                                        Icons.edit,
                                        size: 18,
                                        color: MaterialTheme.lime500.value,
                                      ),
                                    ],
                                  ],
                                ),
                                if (widget.hasCustomPrice) ...[
                                  Text(
                                    'Preço alterado',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                          fontSize: 15,
                                          height: 0.8,
                                          fontStyle: FontStyle.italic,
                                        ),
                                  ),
                                ],
                              ] else ...[
                                if (!getIt<OrderWalletCubit>()
                                        .hasValidActiveOrder ||
                                    Helpers.getCurrentUrlPath(context) ==
                                        AppRoutes.favorites.path)
                                  const SizedBox.shrink()
                                else
                                  Text(
                                    'Preço não disponível',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                          fontSize: 15,
                                          height: 0.8,
                                        ),
                                  ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (widget.onInfoTap != null)
              Positioned(
                bottom: -10,
                right: -10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(14),
                      bottomRight: Radius.circular(14),
                    ),
                  ),
                  child: InkWell(
                    onTap: widget.onInfoTap,
                    borderRadius: BorderRadius.circular(8),
                    child: Text(
                      'Ver detalhes',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.surface,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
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
                            product: widget.product,
                          );
                          setState(() {
                            isFavorite = !isFavorite;
                          });
                        },
                      );
                    },
                  ),
                  const Gap(6),
                  widget.product.promotion != null &&
                          widget.product.promotion!.isEmptyPromotion
                      ? const ChipPromotion(
                          oldPromotionChip: true,
                        )
                      : SizedBox.fromSize(
                          size: const Size(0, 33),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
      desktopChild: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) {
          if (isFavorite) {
            return;
          }
          if (_timer != null) {
            _timer!.cancel();
          }
          _timer = Timer(const Duration(milliseconds: 200), () {
            setState(() {
              isHovering = true;
            });
          });
        },
        onExit: (_) {
          if (_timer != null) {
            _timer!.cancel();
          }

          _timer = Timer(const Duration(milliseconds: 50), () {
            setState(() {
              isHovering = false;
              didClickWhileHovering = false;
            });
          });
        },
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: widget.onTap ??
              () {
                _pushProductDetails(context);
              },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: widget.type == ProductCardType.vertical
                    ? MaterialTheme.isCompactScreen(context)
                        ? 190
                        : 264
                    : double.infinity,
                padding: EdgeInsets.all(
                    widget.size == ProductCardSize.small ? 12 : 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
                child: Flex(
                  direction: widget.size == ProductCardSize.small
                      ? Axis.horizontal
                      : Axis.vertical,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: widget.type == ProductCardType.horizontal
                      ? MainAxisAlignment.spaceBetween
                      : MainAxisAlignment.start,
                  children: [
                    widget.product.images == null ||
                            widget.product.images!.isEmpty
                        ? Container(
                            height: widget.size == ProductCardSize.small
                                ? 120
                                : 150,
                            width: widget.size == ProductCardSize.small
                                ? 120
                                : null,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surfaceDim,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Theme.of(context).colorScheme.outline,
                              ),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.hide_image_outlined,
                                size: 40,
                                weight: 1,
                                color: Theme.of(context).colorScheme.outline,
                              ),
                            ),
                          )
                        : IgnorePointer(
                            ignoring: !widget.imagePreview,
                            child: BaseImageDisplay(
                              height: widget.size == ProductCardSize.small
                                  ? 120
                                  : 150,
                              width: widget.size == ProductCardSize.small
                                  ? 150
                                  : double.infinity,
                              imageUrls: widget.product.images
                                  ?.map((e) => e.url!)
                                  .toList(),
                            ),
                          ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          widget.type == ProductCardType.vertical
                              ? const SizedBox(height: 6)
                              : const SizedBox.shrink(),
                          Text(
                            widget.product.name ?? 'Nome não disponível',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: widget.size == ProductCardSize.small
                                      ? 14
                                      : 16,
                                  // fontWeight: FontWeight.bold,
                                ),
                          ),
                          widget.type == ProductCardType.horizontal
                              ? const SizedBox(height: 4)
                              : const SizedBox.shrink(),
                          Text(
                            widget.product.brand != null
                                ? 'Marca: ${widget.product.brand!.description?.toUpperCase()}'
                                : 'Marca não disponível',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  fontSize: widget.size == ProductCardSize.small
                                      ? 12
                                      : 15,
                                ),
                          ),
                          widget.type == ProductCardType.horizontal
                              ? const SizedBox(height: 4)
                              : const SizedBox.shrink(),
                          Text(
                            widget.product.supplierReference != null
                                ? 'Ref. Forn: ${widget.product.supplierReference}'
                                : 'Referência fornecedor não disponível',
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  fontSize: widget.size == ProductCardSize.small
                                      ? 12
                                      : 14,
                                ),
                          ),
                          Material(
                            type: MaterialType.transparency,
                            child: ListTile(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              onTap: widget.product.applications != null
                                  ? () async {
                                      await ProductApplicationsDialog.show(
                                        context,
                                        application:
                                            widget.product.applications!,
                                      );
                                    }
                                  : null,
                              contentPadding: EdgeInsets.zero,
                              title: Row(
                                children: [
                                  Icon(
                                    Icons.info_outline_rounded,
                                    size: 16,
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                  ),
                                  const Gap(6),
                                  Text(
                                    'Aplicações:',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          fontSize: 15,
                                          height: 0.8,
                                        ),
                                  ),
                                ],
                              ),
                              subtitle: Text(
                                widget.product.applications ?? 'Não disponível',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      fontSize: 14,
                                    ),
                              ),
                            ),
                          ),
                          if (widget.showQuantity) ...[
                            const Gap(6),
                            RichText(
                              text: TextSpan(
                                text: 'Estoque disponível: ',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Colors.black,
                                      fontSize:
                                          widget.size == ProductCardSize.small
                                              ? 12
                                              : 14,
                                    ),
                                children: [
                                  TextSpan(
                                    text: '${widget.product.availableStorage}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                          fontSize: widget.size ==
                                                  ProductCardSize.small
                                              ? 12
                                              : 14,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          widget.type == ProductCardType.horizontal
                              ? const SizedBox(height: 6)
                              : const SizedBox.shrink(),
                          InkWell(
                            onTap: widget.onPriceChange,
                            borderRadius: BorderRadius.circular(8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (widget.product.origin ==
                                    ProductOrigin.fraga)
                                  const SizedBox.shrink()
                                else if ((getIt<OrderWalletCubit>()
                                        .hasValidActiveOrder &&
                                    (widget.product.price?.negotiationPrice !=
                                            null &&
                                        widget.product.price
                                                ?.negotiationPrice !=
                                            0))) ...[
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      ProductPriceInfo(
                                        isProductCard: true,
                                        price: widget
                                            .product.price?.negotiationPrice,
                                        productPrice: widget.product.price,
                                        hasPromotion:
                                            widget.product.promotion != null,
                                      ),
                                      if (widget.onPriceChange != null) ...[
                                        const Gap(6),
                                        Icon(
                                          Icons.edit,
                                          size: 18,
                                          color: MaterialTheme.lime500.value,
                                        ),
                                      ],
                                    ],
                                  ),
                                  if (widget.product.price?.description != null)
                                    Text(
                                      widget.product.price!.description!,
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
                                  if (widget.hasCustomPrice) ...[
                                    Text(
                                      'Preço alterado',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                            fontSize: 15,
                                            height: 0.8,
                                            fontStyle: FontStyle.italic,
                                          ),
                                    ),
                                  ],
                                ] else ...[
                                  if (!getIt<OrderWalletCubit>()
                                          .hasValidActiveOrder ||
                                      Helpers.getCurrentUrlPath(context) ==
                                          AppRoutes.favorites.path)
                                    const SizedBox.shrink()
                                  else
                                    Text(
                                      'Preço não disponível',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                            fontSize: 15,
                                            height: 0.8,
                                          ),
                                    ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        widget.quantity != null
                            ? Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  '${widget.quantity} ${(widget.product.physicalCharacteristics?.unit)}.',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        fontSize:
                                            widget.size == ProductCardSize.small
                                                ? 12
                                                : 14,
                                      ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ],
                    ),
                  ],
                ),
              ),
              if (widget.onInfoTap != null)
                Positioned(
                  bottom: -10,
                  right: -10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(14),
                        bottomRight: Radius.circular(14),
                      ),
                    ),
                    child: InkWell(
                      onTap: widget.onInfoTap,
                      borderRadius: BorderRadius.circular(8),
                      child: Text(
                        'Ver detalhes',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.surface,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned(
                top: 4,
                left: 8,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    widget.product.promotion != null &&
                            widget.product.promotion!.isEmptyPromotion
                        ? const ChipPromotion()
                        : SizedBox.fromSize(
                            size: const Size(0, 33),
                          ),
                  ],
                ),
              ),
              BlocBuilder<FavoriteCubit, FavoriteState>(
                builder: (context, state) {
                  return Positioned(
                    top: 10,
                    right: 10,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 150),
                      opacity: (((isHovering) || isFavorite) ||
                              didClickWhileHovering)
                          ? 1
                          : 0,
                      child: Visibility(
                        visible: ((isHovering || isFavorite) ||
                            didClickWhileHovering),
                        child: FavoriteButton(
                          isFavorite: isFavorite,
                          onPressed: () {
                            _favoriteCubit.addProductToWishList(
                              product: widget.product,
                            );
                            setState(() {
                              if (isHovering) {
                                didClickWhileHovering = true;
                              }
                              isFavorite = !isFavorite;
                            });
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
