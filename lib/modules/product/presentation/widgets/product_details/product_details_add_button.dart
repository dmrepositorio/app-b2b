// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_button.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_states.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/product_details/product_details_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/product_details/product_details_states.dart';

class ProductDetailsAddButton extends StatelessWidget {
  final String productId;
  final bool isFloatingActionButton;
  final Widget? floatingActionButtonChild;

  const ProductDetailsAddButton({
    super.key,
    required this.productId,
    this.isFloatingActionButton = true,
    this.floatingActionButtonChild,
  });

  @override
  Widget build(BuildContext context) {
    final productDetailsCubit = context.read<ProductDetailsCubit>();
    if (!isFloatingActionButton) {
      return BlocBuilder<OrdersCubit, OrdersState>(builder: (context, state) {
        return SizedBox(
          width: 200,
          child: BaseButton(
            expands: false,
            child: state is OrdersLoading &&
                    Helpers.getCurrentUrlPath(context) != AppRoutes.orders.path
                ? SizedBox(
                    height: 26,
                    width: 26,
                    child: CircularProgressIndicator(
                      color: Theme.of(context).colorScheme.surface,
                    ),
                  )
                : Text(
                    'ADICIONAR',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
            onPressed: () async {
              if (productDetailsCubit.state is ProductDetailsLoading) {
                return;
              }
              // await _add(context);
              await productDetailsCubit.addProduct(
                context,
                productId: productId,
              );
            },
          ),
        );
      });
    }

    return FloatingActionButton(
      onPressed: () async {
        // await _add(context);
        await productDetailsCubit.addProduct(
          context,
          productId: productId,
        );
      },
      child: floatingActionButtonChild ?? const Icon(Icons.add_shopping_cart),
    );
  }

  // Future<void> _add(BuildContext context) async {
  //   final router = GoRouter.of(context);
  //   final orderWalletCubit = context.read<OrderWalletCubit>();
  //   final ordersCubit = context.read<OrdersCubit>();
  //   final cubit = context.read<ProductDetailsCubit>();
  //   if (ordersCubit.activeOrders.isEmpty) {
  //     await ordersCubit.loadOrders();
  //   }
  //   if (!context.mounted) return;
  //   bool hasError = false;
  //   bool newOrder = false;
  //   if (orderWalletCubit.activeOrder == null &&
  //       ordersCubit.activeOrders.isEmpty) {
  //     await OrderHeaderModal.show(context).then((value) {
  //       if (orderWalletCubit.activeOrder == null) {
  //         hasError = true;
  //         if (!context.mounted) return;
  //         context.showFlash<bool>(
  //           duration: const Duration(seconds: 10),
  //           builder: (context, controller) {
  //             return CustomBar(
  //               title: 'Nenhum pedido ativo',
  //               message: 'Crie um pedido para adicionar produtos',
  //               icon: Icons.warning_amber_rounded,
  //               controller: controller,
  //             );
  //           },
  //         );

  //         return;
  //       }
  //       newOrder = true;
  //     });
  //   } else if (orderWalletCubit.activeOrder == null &&
  //       ordersCubit.activeOrders.isNotEmpty) {
  //     await OrdersChooseModal.show(
  //       context: context,
  //     ).then((value) {
  //       if (orderWalletCubit.activeOrder == null) {
  //         hasError = true;
  //         if (!context.mounted) return;
  //         context.showFlash<bool>(
  //           duration: const Duration(seconds: 10),
  //           builder: (context, controller) {
  //             return CustomBar(
  //               title: 'Nenhum pedido ativo',
  //               message: 'Crie um pedido para adicionar produtos',
  //               icon: Icons.warning_amber_rounded,
  //               controller: controller,
  //             );
  //           },
  //         );

  //         return;
  //       }
  //       newOrder = true;
  //     });
  //   }

  //   if (hasError) return;

  //   if (!context.mounted) return;

  //   if (newOrder) {
  //     cubit.clear();
  //     final newProduct = await cubit.searchProductById(
  //       id: productId,
  //     );
  //     while (router.canPop()) {
  //       router.pop();
  //     }

  //     if (newProduct == null) return;
  //     router.pushRoute(
  //       AppRoutes.productDetails,
  //       pathParameters: {'id': newProduct.id},
  //       extra: {
  //         'product': newProduct,
  //         'triggerModal': true,
  //       },
  //     );
  //     return;
  //   }

  //   cubit.setCandidateProduct(
  //     product: cubit.product!,
  //   );
  //   await ProductDetailsAddItemModal.show(context).then((value) {
  //     cubit.clear();
  //   });
  // }
}
