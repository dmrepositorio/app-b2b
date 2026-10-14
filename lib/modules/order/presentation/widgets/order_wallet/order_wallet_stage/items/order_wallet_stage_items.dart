// Flutter imports:
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_debit_info_widget.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flash/flash_helper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:jslabs_theme/widgets/primitives/base_button.dart';
import 'package:jslabs_theme/widgets/primitives/base_circular_loading_indicator.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/clearance/domain/entities/clearance.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/items/order_wallet_item_card.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/items/order_wallet_items_table/order_wallet_items_table.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/items/order_wallet_remove_item_dialog.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/product_details/product_details_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/product_details/product_details_states.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/product_clearances_modal.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/product_details_add_item_modal.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/product_exception_modal.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/search_result_list/search_result_list_not_found.dart';

class OrderWalletStageItems extends StatelessWidget {
  const OrderWalletStageItems({
    super.key,
  });

  void _onSearch(BuildContext context) {
    if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
      final searchBarCubit = getIt<SearchBarCubit>();
      searchBarCubit.webSearchBarFocusNode.requestFocus();
      return;
    }
    context.pushNamed(AppRoutes.search.name);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderWalletCubit>();
    // final router = GoRouter.of(context);
    return BlocBuilder<OrderWalletCubit, OrderWalletState>(
      builder: (context, state) {
        return !cubit.hasItems
            ? SizedBox(
                height: MediaQuery.of(context).size.height * 0.5,
                width: double.infinity,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SearchResultListNotFound(
                      message: 'Nenhum item encontrado.',
                    ),
                    const Gap(16),
                    BaseButton(
                      expands: false,
                      filled: false,
                      onPressed: () {
                        _onSearch(context);
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Hero(
                            tag: 'search',
                            child: Icon(
                              Icons.search,
                              color: Theme.of(context).colorScheme.primary,
                              size: 26,
                            ),
                          ),
                          const Gap(8),
                          Text('Buscar produtos',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  )),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            : Padding(
                padding: const EdgeInsets.only(bottom: 100),
                child: Column(
                  children: [
                    if ((state is! OrderWalletLoading) &&
                        MaterialTheme.isCompactScreen(context))
                      const CustomerDebitInfoWidget(),
                    SizedBox(
                      width: double.infinity,
                      child: SelectableText(
                        Helpers.isOrder(cubit.order?.orderHeader.operation?.id)
                            ? 'Itens do Pedido'
                            : 'Itens do Orçamento',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    const Gap(16),
                    if (MaterialTheme.getScreenSize(context) !=
                        ScreenSize.compact)
                      OrderWalletItemsTable(
                        isReadOnly: (cubit.user?.profile?.isB2B ?? false),
                        b2b: (cubit.user?.profile?.isB2B ?? false),
                        items: (cubit.user?.profile?.isB2B ?? false)
                            ? cubit.order!.items
                            : null,
                      )
                    else
                      ListView.separated(
                        controller: cubit.scrollController,
                        itemCount: cubit.filteredItems.length,
                        shrinkWrap: true,
                        itemBuilder: (context, index) {
                          final item = cubit.filteredItems[index].keys.first;
                          // final quantity =
                          //     cubit.filteredItems[index].values.first;
                          return Dismissible(
                            key: UniqueKey(),
                            direction: DismissDirection.endToStart,
                            confirmDismiss: (direction) async {
                              bool removeProduct = false;
                              await showDialog(
                                context: context,
                                builder: (context) {
                                  return OrderWalletRemoveItemDialog(
                                    state: OrderWalletWarning(
                                      title: 'Remover item',
                                      message:
                                          'Deseja realmente remover o item do orçamento?',
                                    ),
                                    onConfirm: () {
                                      removeProduct = true;
                                    },
                                  );
                                },
                              );
                              return removeProduct;
                            },
                            background: Align(
                              alignment: Alignment.centerRight,
                              child: Icon(
                                Icons.delete_outline_rounded,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            onDismissed: (direction) {
                              cubit.removeOrderItem(
                                removeProduct: true,
                                sequence: item.sequence!,
                              );
                            },
                            child: BlocBuilder<ProductDetailsCubit,
                                ProductDetailsState>(
                              builder: (context, state) {
                                return OrderWalletItemCard(
                                  onTap: () async {
                                    final product = item.product;
                                    final productDetailsCubit =
                                        context.read<ProductDetailsCubit>();
                                    if (!context.mounted) return;

                                    showModalBottomSheet(
                                      context: context,
                                      isDismissible: false,
                                      enableDrag: false,
                                      builder: (context) {
                                        return const SizedBox(
                                          height: 400,
                                          child: Center(
                                            child:
                                                BaseCircularLoadingIndicator(),
                                          ),
                                        );
                                      },
                                    );

                                    await productDetailsCubit.loadProduct(
                                      productId: product.id.toString(),
                                    );

                                    if (!context.mounted) return;
                                    context.pop();

                                    productDetailsCubit.setCandidateProduct(
                                      product: productDetailsCubit.product ??
                                          product,
                                      discountPercentage:
                                          item.discountPercentage.toDouble(),
                                      discountValue: double.parse(item
                                          .discountValue
                                          .toStringAsFixed(2)),
                                      quantity: item.quantity,
                                      discountType: DiscountType.value,
                                      customPrice: item.price.toDouble(),
                                    );

                                    ProductDetailsError? exception;
                                    ProductDetailsError? error;
                                    List<Clearance> clearances = [];

                                    await ProductDetailsAddItemModal.show(
                                      context,
                                      sequence: item.sequence!,
                                      shouldRemove: true,
                                      profitMargin:
                                          item.profitMargin?.toDouble(),
                                      onClearances: (clearancesResult) async {
                                        clearances = clearancesResult;
                                      },
                                      onException: (exceptionResult) async {
                                        exception = exceptionResult;
                                      },
                                      onError: (errorResult) async {
                                        error = errorResult;
                                      },
                                      onItemRemove: (result) {
                                        if (result) {
                                          cubit.removeOrderItem(
                                            removeProduct: true,
                                            sequence: item.sequence!,
                                          );
                                        }
                                      },
                                    ).then((value) async {
                                      if (exception != null) {
                                        productDetailsCubit.clear();
                                        if (!context.mounted) return;
                                        await ProductExceptionModal.show(
                                          context: context,
                                          message: exception!.message,
                                          title: exception!.title,
                                        );
                                        return;
                                      }

                                      if (error != null) {
                                        productDetailsCubit.clear();
                                        if (!context.mounted) return;
                                        context.showFlash<bool>(
                                          duration: const Duration(seconds: 10),
                                          builder: (context, controller) {
                                            return CustomBar(
                                              title: error!.title,
                                              message: error!.message,
                                              icon: Icons.warning_amber_rounded,
                                              controller: controller,
                                            );
                                          },
                                        );
                                      }

                                      if (clearances.isNotEmpty) {
                                        if (!context.mounted) return;
                                        ProductClearancesModal.show(
                                          context: context,
                                          clearances: clearances,
                                        );
                                      }

                                      productDetailsCubit.clear();
                                      cubit.loadOrder(
                                        orderId: cubit.activeOrder?.id,
                                        searchClearances: true,
                                      );
                                    });
                                  },
                                  orderItem: item,
                                );
                              },
                            ),
                          );
                        },
                        separatorBuilder: (context, index) {
                          return const SizedBox(
                            height: 16,
                          );
                        },
                      ),
                    const Gap(16),
                    BaseButton(
                      expands: false,
                      filled: false,
                      onPressed: () {
                        _onSearch(context);
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.search,
                            color: Theme.of(context).colorScheme.primary,
                            size: 26,
                          ),
                          const Gap(8),
                          Text(
                            'Buscar produtos',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
      },
    );
  }
}
