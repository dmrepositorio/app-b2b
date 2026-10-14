import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:jslabs_theme/widgets/primitives/base_card.dart';
import 'package:jslabs_theme/widgets/primitives/base_shimmer.dart';
import 'package:app_jspecas/core/routes/app_router.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_listing.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_states.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/orders/order_listing_card.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/orders/order_listing_card_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class OrdersList extends StatelessWidget {
  final List<OrderListing> orders;
  final int itemCount;
  const OrdersList({
    super.key,
    this.itemCount = 0,
    required this.orders,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrdersCubit>();
    final router = getIt<GoRouter>();
    return BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, state) {
        if (MaterialTheme.getScreenSize(context) == ScreenSize.compact) {
          return ListView.separated(
            clipBehavior: Clip.none,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: itemCount,
            itemBuilder: (context, index) {
              if (index >= orders.length) {
                return const OrderListingCardShimmer(
                  itemCount: 1,
                );
              }

              final order = orders[index];

              return Dismissible(
                key: UniqueKey(),
                direction: Helpers.canDeleteOrder(
                  operationType: order.operationType,
                  confirmed: (order.isConfirmedBySystem ||
                      (order.clearancesLength ?? 0) > 0),
                )
                    ? DismissDirection.endToStart
                    : DismissDirection.none,
                confirmDismiss: (direction) async {
                  bool removeProduct = false;
                  await showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        title: Text(
                          'Excluir ${Helpers.isOrder(order.id) ? 'Pedido' : 'Orçamento'}',
                        ),
                        content: Text(
                          'Deseja realmente excluir o ${Helpers.isOrder(order.id) ? 'pedido' : 'orçamento'} ${order.id}?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            child: const Text('Cancelar'),
                          ),
                          TextButton(
                            onPressed: () {
                              removeProduct = true;
                              Navigator.of(context).pop();
                            },
                            child: const Text('Excluir'),
                          ),
                        ],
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
                onDismissed: (direction) async {
                  await cubit.deleteOrder(order: order);
                },
                child: OrderListingCard(
                  order: order,
                  isActive: cubit.activeOrder?.id == order.id.toInt(),
                  onTap: () async {
                    if (cubit.activeOrder == null) {
                      await cubit.setActiveOrder(order: order);
                    }

                    if (cubit.activeOrder?.id != order.id.toInt()) {
                      await cubit.setActiveOrder(order: order);
                    }

                    router.pushRoute(
                      AppRoutes.orderWallet,
                      pathParameters: {
                        'id': order.id.toString(),
                      },
                    );
                  },
                ),
              );
            },
            separatorBuilder: (context, index) => const Gap(8),
          );
        } else {
          return GridView.builder(
            itemCount: itemCount,
            shrinkWrap: true,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: Helpers.getGridCrossAxisCount(
                context,
                minCount: 3,
              ),
              mainAxisExtent: 190,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
            ),
            itemBuilder: (context, index) {
              if (index >= orders.length) {
                return const BaseCard(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 18,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          BaseShimmer(
                            height: 14,
                            width: 140,
                          ),
                          Spacer(),
                          BaseShimmer(
                            height: 14,
                            width: 70,
                          ),
                        ],
                      ),
                      Gap(18),
                      BaseShimmer(
                        height: 14,
                        width: 200,
                      ),
                      Gap(18),
                      BaseShimmer(
                        height: 14,
                        width: 100,
                      ),
                    ],
                  ),
                );
              }

              final order = orders[index];
              return OrderListingCard(
                order: order,
                isActive: cubit.activeOrder?.id == order.id.toInt(),
                onTap: () async {
                  if (cubit.activeOrder == null) {
                    await cubit.setActiveOrder(order: order);
                  }

                  if (cubit.activeOrder?.id != order.id.toInt()) {
                    await cubit.setActiveOrder(order: order);
                  }

                  router.pushRoute(
                    AppRoutes.orderWallet,
                    pathParameters: {
                      'id': order.id.toString(),
                    },
                  );
                },
              );
            },
          );
        }
      },
    );
  }
}
