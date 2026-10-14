import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/routes/app_router.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/favorite/presentation/bloc/favorite_cubit.dart';
import 'package:app_jspecas/modules/favorite/presentation/widgets/favorite_button.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/orders/orders_choose_modal.dart';
import 'package:app_jspecas/modules/product/data/models/product_model.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_quantity_selector_v2.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_table_add_button.dart';
import 'package:brasil_fields/brasil_fields.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:jslabs_theme/widgets/primitives/base_image_display.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:universal_html/html.dart' as html;

class SearchResultDataTableSource extends DataTableSource {
  final List<ProductListing> products;
  final BuildContext context;
  final bool isLoadingPrice;
  late FavoriteCubit _favoriteCubit;
  late SearchResultCubit _searchResultCubit;
  late bool isFavorite;

  SearchResultDataTableSource({
    required this.products,
    required this.context,
    this.isLoadingPrice = false,
  }) {
    _favoriteCubit = getIt<FavoriteCubit>();
    _searchResultCubit = getIt<SearchResultCubit>();
  }

  double dynamicPositionedPromotion(num price) {
    if (price >= 100 && price <= 999) {
      return 10;
    }

    if (price > 1000 && price < 9999) {
      return -2;
    }

    if (price > 10000) {
      return -14;
    }

    return 16;
  }

  @override
  int get rowCount => products.length;

  @override
  bool get isRowCountApproximate => false;

  @override
  int get selectedRowCount => 0;

  @override
  DataRow? getRow(int index) {
    final product = products[index];

    final bool hasDiscount =
        (product.price?.hasDiscount ?? false) && product.promotion != null;

    return DataRow(
      onSelectChanged: (value) {
        final router = GoRouter.of(context);
        router.pushRoute(
          AppRoutes.productDetails,
          pathParameters: {'id': product.id},
        );
      },
      cells: [
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              FavoriteButton(
                filled: false,
                isFavorite:
                    _favoriteCubit.isProductInWishList(productId: product.id),
                onPressed: () {
                  _favoriteCubit.addProductToWishList(
                      product: ProductModel.fromProductListing(
                    productListing: product,
                  ));

                  notifyListeners();
                },
              ),
              const Gap(8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 80),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: InkWell(
                    onTap: () {
                      final router = GoRouter.of(context);
                      router.pushRoute(
                        AppRoutes.productDetails,
                        pathParameters: {'id': product.id},
                      );
                    },
                    onHover: (value) {},
                    child: BaseImageDisplay(
                      imageUrl: product.images.firstOrNull?.url,
                      width: 80,
                      height: 80,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        DataCell(
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 200),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 2,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.0,
                  ),
                ),
                Text(
                  product.brand.description ?? 'Sem marca',
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        DataCell(
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 200),
            child: Text(
              product.supplierReference.toString(),
              style: const TextStyle(
                fontSize: 16,
              ),
            ),
          ),
        ),
        DataCell(
          Text(
            product.stock.toString(),
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        if ((getIt<OrderWalletCubit>().hasValidActiveOrder)) ...[
          if (product.price == null ||
              ((product.price?.negotiationPrice ?? 0) > 0)) ...[
            DataCell(
              product.price == null
                  ? LoadingAnimationWidget.horizontalRotatingDots(
                      color: MaterialTheme.lime500.value,
                      size: 36,
                    )
                  : Tooltip(
                      message: product.promotion != null
                          ? 'Produto em promoção'
                          : '',
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          if (product.promotion != null)
                            Positioned(
                              top: hasDiscount ? 14 : 0,
                              right: hasDiscount
                                  ? dynamicPositionedPromotion(
                                      product.price!.negotiationPrice!,
                                    )
                                  : -24,
                              bottom: 0,
                              // left: product.price!.hasDiscount ?  : 0,
                              child: Tooltip(
                                message: 'Produto em promoção',
                                child: Icon(
                                  Icons.sell,
                                  color: Theme.of(context).colorScheme.primary,
                                  size: 20,
                                ),
                              ),
                            ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (hasDiscount)
                                Row(
                                  children: [
                                    Text(
                                      'DE: ${UtilBrasilFields.obterReal(
                                        product.price!.basePrice!.toDouble(),
                                        moeda: true,
                                      )}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontSize: 14,
                                            decoration:
                                                TextDecoration.lineThrough,
                                            fontWeight: FontWeight.w400,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .surfaceContainerHigh,
                                          ),
                                    ),
                                    const Gap(6),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.arrow_downward_rounded,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                          size: 14,
                                        ),
                                        const Gap(2),
                                        Text(
                                          '${product.price!.discountPercent}%',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                height: 1.2,
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color:
                                                    MaterialTheme.lime500.value,
                                              ),
                                        )
                                      ],
                                    )
                                  ],
                                ),
                              Text(
                                UtilBrasilFields.obterReal(
                                  product.price!.negotiationPrice!.toDouble(),
                                  moeda: true,
                                ),
                                style: TextStyle(
                                  color: MaterialTheme.lime500.value,
                                  fontWeight: FontWeight.w600,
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
            ),
            DataCell(
              ConstrainedBox(
                constraints: const BoxConstraints(
                  maxHeight: 30,
                ),
                child: ProductQuantitySelectorV2(
                  enabled: product.storages.isNotEmpty,
                  initialQuantity:
                      _searchResultCubit.getProductQuantity(product.id),
                  availableQuantity:
                      product.storages.firstOrNull?.quantity?.toInt() ?? 0,
                  isTextEditable: product.storages.isNotEmpty,
                  onQuantityChange: (quantity) {
                    _searchResultCubit.updateProductQuantities(
                      product,
                      quantity,
                    );
                  },
                  onAdd: (quantity) {
                    _searchResultCubit.updateProductQuantities(
                      product,
                      quantity,
                    );
                  },
                  onRemove: (quantity) {
                    _searchResultCubit.updateProductQuantities(
                      product,
                      quantity,
                    );
                  },
                ),
              ),
            ),
            DataCell(
              (product.storages.isEmpty)
                  ? MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              icon: const Icon(
                                Icons.warning_amber_outlined,
                              ),
                              title: const Text('Produto sem estoque'),
                              content: Text(
                                Helpers.insufficientStorageMessage(product),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    if (context.canPop()) {
                                      context.pop();
                                    }
                                  },
                                  child: const Text('OK'),
                                ),
                              ],
                            ),
                          );
                        },
                        child: Chip(
                          avatar: Icon(
                            Icons.warning_amber_outlined,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                          backgroundColor:
                              Theme.of(context).colorScheme.outline,
                          label: Text('Filial sem estoque',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.onSurface,
                                  )),
                        ),
                      ),
                    )
                  : ProductTableAddButton(
                      product: product,
                    ),
            ),
          ] else ...[
            DataCell(
              Stack(
                clipBehavior: Clip.none,
                children: [
                  if (product.promotion != null)
                    Positioned(
                      top: 0,
                      right: -24,
                      bottom: 0,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: Tooltip(
                          message: 'Produto em promoção',
                          child: Icon(
                            Icons.sell,
                            color: Theme.of(context).colorScheme.primary,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  Text(
                    'Sem preço',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            DataCell(
              ConstrainedBox(
                constraints: const BoxConstraints(
                  maxHeight: 30,
                ),
                child: ProductQuantitySelectorV2(
                  enabled: false,
                  availableQuantity: product.stock,
                  onAdd: (quantity) {},
                  onRemove: (quantity) {},
                ),
              ),
            ),
            DataCell(
              IconButton.filled(
                style: ButtonStyle(
                  iconColor: WidgetStateProperty.all(
                    Theme.of(context).colorScheme.onPrimary,
                  ),
                  shape: WidgetStateProperty.all(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                icon: const Icon(
                  Icons.add_shopping_cart_rounded,
                  size: 20,
                ),
                onPressed: null,
              ),
              // SizedBox.shrink(),
            ),
          ],
        ] else ...[
          DataCell(
            FilledButton.icon(
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.all(
                  MaterialTheme.lime500.value,
                ),
                padding: WidgetStateProperty.all(
                  const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                ),
                shape: WidgetStateProperty.all(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              icon: const Icon(
                Icons.add_shopping_cart_rounded,
                size: 20,
              ),
              label: Text(
                'Crie um pedido para ver o preço',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPressed: () {
                final ordersCubit = getIt<OrdersCubit>();
                if (ordersCubit.activeOrders.isEmpty) {
                  ordersCubit.loadOrders();
                }

                OrdersChooseModal.show(
                  context: context,
                ).then(
                  (value) {
                    if (getIt<OrderWalletCubit>().hasValidActiveOrder) {
                      html.window.location.reload();
                    }
                  },
                );
              },
            ),
          ),
          DataCell(
            ConstrainedBox(
              constraints: const BoxConstraints(
                maxHeight: 30,
              ),
              child: ProductQuantitySelectorV2(
                enabled: false,
                availableQuantity: product.stock,
                onAdd: (quantity) {},
                onRemove: (quantity) {},
              ),
            ),
          ),
          DataCell(
            IconButton.filled(
              style: ButtonStyle(
                iconColor: WidgetStateProperty.all(
                  Theme.of(context).colorScheme.onPrimary,
                ),
                shape: WidgetStateProperty.all(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              icon: const Icon(
                Icons.add_shopping_cart_rounded,
                size: 20,
              ),
              onPressed: null,
            ),
            // SizedBox.shrink(),
          ),
        ],
      ],
    );
  }
}
