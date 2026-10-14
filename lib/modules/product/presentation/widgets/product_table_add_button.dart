import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/config/environment_config.dart';
import 'package:app_jspecas/core/presentation/widgets/snack_bar_manager.dart';
import 'package:app_jspecas/core/routes/app_router.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/product/data/models/product_model.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/product_details/product_details_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/product_details_add_item_modal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';

class ProductTableAddButton extends StatefulWidget {
  final ProductListing product;
  final bool fromListing;

  const ProductTableAddButton({
    super.key,
    required this.product,
    this.fromListing = false,
  });

  @override
  State<ProductTableAddButton> createState() => _ProductTableAddButtonState();
}

class _ProductTableAddButtonState extends State<ProductTableAddButton> {
  late final SearchResultCubit _searchResultCubit;
  late final ProductDetailsCubit _productDetailsCubit;

  ProductListing get product => widget.product;

  bool isLoading = false;

  @override
  void initState() {
    _searchResultCubit = context.read<SearchResultCubit>();
    _productDetailsCubit = context.read<ProductDetailsCubit>();

    super.initState();
  }

  void setLoading(bool loading) {
    setState(() {
      isLoading = loading;
    });
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: product.price == null && product.storages.isNotEmpty
          ? null
          : () async {
              if (getIt<EnvironmentConfig>().hasQuickCart &&
                  (getIt<MenuCubit>().user?.profile?.isB2B ?? false)) {
                setLoading(true);
                await _productDetailsCubit.quickAdd(
                  product: ProductModel.fromProductListing(
                    productListing: product,
                  ),
                  onException: (exception) {
                    SnackBarManager.show(
                      context,
                      message: exception.message,
                      type: CustomBarType.error,
                    );
                  },
                  onSuccess: () {
                    SnackBarManager.show(
                      context,
                      message: 'Produto adicionado ao carrinho',
                      type: CustomBarType.success,
                      onTap: () {
                        final orderWalletCubit =
                            context.read<OrderWalletCubit>();
                        GoRouter.of(context).pushRoute(
                          AppRoutes.orderWallet,
                          pathParameters: {
                            'id': orderWalletCubit.activeOrder!.id.toString(),
                          },
                          extra: {
                            'orderId': orderWalletCubit.activeOrder?.id,
                          },
                        );
                      },
                    );
                  },
                );
                setLoading(false);
                return;
              }

              _productDetailsCubit.loadProduct(
                productId: product.id,
                product: ProductModel.fromProductListing(
                  productListing: product,
                ),
              );
              _productDetailsCubit.setCandidateProduct(
                product: ProductModel.fromProductListing(
                  productListing: product,
                ),
              );
              ProductDetailsAddItemModal.show(
                context,
                initialQuantity: _searchResultCubit.getProductQuantity(
                  product.id,
                ),
                onError: (error) {},
              );
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: product.price == null && product.storages.isNotEmpty
              ? Theme.of(context).colorScheme.primary.withOpacity(0.7)
              : Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(8),
        ),
        child: isLoading
            ? SizedBox(
                height: widget.fromListing ? 26 : 20,
                width: widget.fromListing ? 26 : 20,
                child: const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Icon(
                Icons.add_shopping_cart_rounded,
                color: Theme.of(context).colorScheme.onPrimary,
                size: widget.fromListing ? 26 : 20,
              ),
      ),
    );
  }
}
