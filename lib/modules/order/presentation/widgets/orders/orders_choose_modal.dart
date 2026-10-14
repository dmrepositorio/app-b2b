// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';

import 'package:jslabs_theme/widgets/dialog/base_modal_dialog.dart';
import 'package:jslabs_theme/widgets/primitives/base_button.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/company/presentation/bloc/company_selector_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_states.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_header/order_header_modal.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/orders/order_listing_card.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/orders/order_listing_card_shimmer.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

// ignore: unused_import

class OrdersChooseModal extends StatefulWidget {
  const OrdersChooseModal({
    super.key,
  });

  @override
  State<OrdersChooseModal> createState() => _OrdersChooseModalState();

  static Future<void> show({
    required BuildContext context,
  }) async {
    if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
      await showDialog(
        context: context,
        builder: (context) {
          return const OrdersChooseModal();
        },
      );
      return;
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useRootNavigator: true,
      builder: (context) {
        return const OrdersChooseModal();
      },
    );
  }
}

class _OrdersChooseModalState extends State<OrdersChooseModal> {
  late final OrdersCubit cubit;
  late final GoRouter router;

  @override
  void initState() {
    super.initState();

    cubit = context.read<OrdersCubit>();
    router = GoRouter.of(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, state) {
        if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
          return BaseModalDialog(
            // title: 'Escolha um pedido',
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Selecione um pedido existente',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    const Gap(16),
                    Expanded(
                      child: BaseButton(
                        child: Text(
                          'Criar novo pedido',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        onPressed: () async {
                          await OrderHeaderModal.show(context);
                          // router.pop();
                        },
                      ),
                    ),
                  ],
                ),
                _form(state),
              ],
            ),
          );
        }
        return BaseModalBottomSheet(
          icon: Icons.remove_shopping_cart_outlined,
          title: 'Nenhum pedido ativo',
          child: _form(state),
        );
      },
    );
  }

  Widget _form(OrdersState state) {
    return state is OrdersLoading
        ? SizedBox(
            height: 300,
            child: ListView.separated(
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: 3,
              itemBuilder: (context, index) {
                return const OrderListingCardShimmer();
              },
              separatorBuilder: (context, index) => const Gap(8),
            ),
          )
        : SizedBox(
            height: MediaQuery.of(context).size.height * 0.5,
            child: RefreshIndicator(
              triggerMode: RefreshIndicatorTriggerMode.onEdge,
              onRefresh: () async {
                cubit.resetPageAndOrders();
                await cubit.loadOrders();
              },
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    if (MaterialTheme.getScreenSize(context) ==
                        ScreenSize.compact) ...[
                      BaseButton(
                        child: Text(
                          'Criar novo pedido',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        onPressed: () async {
                          await OrderHeaderModal.show(context);

                          router.pop();
                        },
                      ),
                      const Gap(16),
                      Row(
                        children: [
                          Expanded(
                            child: Divider(
                              height: 1,
                              color: Theme.of(context)
                                  .colorScheme
                                  .secondaryContainer,
                            ),
                          ),
                          const Gap(8),
                          Text(
                            'OU',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .secondaryContainer,
                                ),
                          ),
                          const Gap(8),
                          Expanded(
                            child: Divider(
                              height: 1,
                              color: Theme.of(context)
                                  .colorScheme
                                  .secondaryContainer,
                            ),
                          ),
                        ],
                      ),
                      const Gap(16),
                      Text(
                        'Selecione um pedido existente',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ],
                    const Gap(16),
                    if (MaterialTheme.getScreenSize(context) ==
                        ScreenSize.compact)
                      ListView.separated(
                        padding: EdgeInsets.zero,
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: cubit.activeOrders.length,
                        itemBuilder: (context, index) {
                          final order = cubit.activeOrders[index];

                          return OrderListingCard(
                            order: order,
                            topPadding:
                                (order.clearancesLength ?? 0) > 0 ? 8 : 0,
                            isActive: cubit.activeOrder?.id == order.id,
                            showClearanceWarning: false,
                            onTap: () async {
                              await cubit.setActiveOrder(order: order);
                              cubit.setLoading();

                              final newOrder =
                                  await getIt<OrderWalletCubit>().getOrder(
                                orderId: order.id.toInt(),
                              );

                              if (newOrder != null &&
                                  newOrder.orderHeader.stockCompany != null) {
                                await getIt<CompanySelectorCubit>()
                                    .selectCompany(
                                  company: newOrder.orderHeader.stockCompany,
                                );
                              }
                              cubit.updateFilters();
                              router.pop();
                            },
                          );
                        },
                        separatorBuilder: (context, index) => const Gap(8),
                      )
                    else
                      GridView.builder(
                        itemCount: cubit.activeOrders.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: Helpers.getGridCrossAxisCount(
                            context,
                            minCount: 2,
                          ),
                          mainAxisExtent: 170,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                        ),
                        shrinkWrap: true,
                        itemBuilder: (context, index) {
                          final order = cubit.activeOrders[index];

                          return OrderListingCard(
                            order: order,
                            topPadding:
                                (order.clearancesLength ?? 0) > 0 ? 8 : 0,
                            isActive: cubit.activeOrder?.id == order.id,
                            showClearanceWarning: false,
                            onTap: () async {
                              await cubit.setActiveOrder(order: order);
                              router.pop();

                              cubit.setLoading();

                              final newOrder =
                                  await getIt<OrderWalletCubit>().getOrder(
                                orderId: order.id.toInt(),
                              );

                              if (newOrder != null &&
                                  newOrder.orderHeader.stockCompany != null) {
                                await getIt<CompanySelectorCubit>()
                                    .selectCompany(
                                  company: newOrder.orderHeader.stockCompany,
                                );
                              }
                              cubit.updateFilters();
                            },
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
