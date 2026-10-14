import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:jslabs_theme/widgets/primitives/base_chip.dart';
import 'package:jslabs_theme/widgets/primitives/base_overlay_v2.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_transform/order_transform_modal.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:brasil_fields/brasil_fields.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_card.dart';
import 'package:app_jspecas/core/routes/app_router.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_listing.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/orders/order_listing_status.dart';

class OrderListingCard extends StatelessWidget {
  final OrderListing order;
  final VoidCallback? onTap;
  final bool isActive;
  final double? topPadding;
  final bool showClearanceWarning;

  const OrderListingCard({
    super.key,
    required this.order,
    this.onTap,
    this.isActive = false,
    this.topPadding,
    this.showClearanceWarning = true,
  });

  @override
  Widget build(BuildContext context) {
    return SelectionArea(
      child: Padding(
        padding: EdgeInsets.only(top: topPadding ?? 0),
        child: InkWell(
          onTap: () {
            if ((order.isConfirmedBySystem || order.isApproved)) {
              GoRouter.of(context).pushRoute(
                AppRoutes.completedOrderDetails,
                pathParameters: {
                  'id': order.id.toString(),
                },
                extra: {
                  'clearancesLength': (order.clearancesLength != null &&
                          order.clearancesLength! > 0)
                      ? order.clearancesLength.toString()
                      : '0',
                },
                queryParameters: {
                  'clearancesLength': (order.clearancesLength != null &&
                          order.clearancesLength! > 0)
                      ? order.clearancesLength.toString()
                      : '0',
                },
              );
              return;
            }
            if (onTap != null) {
              onTap!();
            }
          },
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                decoration:
                    ((order.clearancesLength ?? 0) > 0 && showClearanceWarning)
                        ? BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: const Border(
                              right: BorderSide(
                                color: Colors.red,
                                width: 3,
                              ),
                            ),
                          )
                        : null,
                child: BaseCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: double.maxFinite,
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          runAlignment: WrapAlignment.spaceBetween,
                          children: [
                            SelectableText.rich(
                              enableInteractiveSelection:
                                  !MaterialTheme.isCompactScreen(context),
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: order.isOrder
                                        ? 'Pedido: '
                                        : 'Orçamento: ',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 20,
                                        ),
                                  ),
                                  TextSpan(
                                    text: order.id.toString(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 20,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              Helpers.dateTimeToString(
                                order.updatedAt,
                                withTime: true,
                              ),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.onSurface,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      // const Gap(8),
                      OrderListingStatus(
                        order: order,
                      ),
                      const Gap(8),
                      Text(
                        '${order.customerId} - ${order.customerName.toTitleCase()}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 18,
                            ),
                      ),
                      ConstrainedBox(
                        constraints: MaterialTheme.getScreenSize(context) ==
                                ScreenSize.compact
                            ? BoxConstraints(
                                maxHeight: isActive ? 60 : 40,
                              )
                            : const BoxConstraints(),
                        child: Flex(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          direction: MaterialTheme.getScreenSize(context) ==
                                  ScreenSize.compact
                              ? Axis.vertical
                              : Axis.horizontal,
                          children: [
                            Flexible(
                              flex: 3,
                              fit: MaterialTheme.getScreenSize(context) ==
                                      ScreenSize.compact
                                  ? FlexFit.tight
                                  : FlexFit.loose,
                              child: Text(
                                order.vlrnota != null
                                    ? UtilBrasilFields.obterReal(
                                        order.vlrnota!.toDouble(),
                                        moeda: true)
                                    : 'R\$ 0,00',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                      color: MaterialTheme.lime500.value,
                                    ),
                              ),
                            ),
                            if (MaterialTheme.getScreenSize(context) !=
                                ScreenSize.compact)
                              const Spacer()
                            else
                              const Gap(8),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 14,
                right: 14,
                child: Row(
                  children: [
                    if (order.canUpdateToOrder &&
                        !(getIt<MenuCubit>().user?.profile?.isB2B ??
                            false)) ...[
                      Tooltip(
                        waitDuration: const Duration(seconds: 1),
                        message:
                            'Esta ação irá transformar o orçamento em um pedido',
                        child: BaseOverlayV2(
                          overlayChildren: [
                            OrderTransformModal(
                              orderId: order.id,
                              onTransformed: () {
                                getIt<OrdersCubit>()
                                  ..resetPageAndOrders()
                                  ..loadOrders();
                              },
                            )
                          ],
                          builder: (context, controller, child) {
                            return BaseChip(
                              icon: Icons.note_add_outlined,
                              label: 'Gerar Pedido',
                              isSelected: true,
                              showHoverEffect: true,
                              compact: MaterialTheme.getScreenSize(context) ==
                                  ScreenSize.compact,
                              onTap: () {
                                if (MaterialTheme.getScreenSize(context) !=
                                    ScreenSize.compact) {
                                  if (controller.isOpen) {
                                    controller.close();
                                  } else {
                                    controller.open();
                                  }
                                  return;
                                }

                                OrderTransformModal.show(
                                  context,
                                  orderId: order.id,
                                  onTransformed: () {
                                    while (context.canPop()) {
                                      context.pop();
                                    }
                                    getIt<OrdersCubit>()
                                      ..resetPageAndOrders()
                                      ..loadOrders();
                                  },
                                );
                              },
                              filled: false,
                            );
                          },
                        ),
                      ),
                    ],
                    if (isActive) ...[
                      const Gap(8),
                      const BaseChip(
                        icon: Icons.check_circle_outline_rounded,
                        label: 'Pedido em andamento',
                        isSelected: true,
                        filled: true,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
