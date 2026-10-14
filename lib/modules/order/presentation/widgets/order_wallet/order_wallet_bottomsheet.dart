// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:brasil_fields/brasil_fields.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_advance_button.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_price_info.dart';

class OrderWalletBottomSheet extends StatefulWidget {
  const OrderWalletBottomSheet({
    super.key,
  });

  @override
  State<OrderWalletBottomSheet> createState() => _OrderWalletBottomSheetState();
}

class _OrderWalletBottomSheetState extends State<OrderWalletBottomSheet> {
  final double _min = 0.155;
  final double _max = 0.30;

  bool _isExpanded = false;

  void toggleExpand() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  void setExpand(bool value) {
    setState(() {
      _isExpanded = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderWalletCubit>();

    return BlocBuilder<OrderWalletCubit, OrderWalletState>(
      builder: (context, state) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
            backgroundBlendMode: BlendMode.overlay,
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, -0.5),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              DraggableScrollableSheet(
                controller: cubit.draggableScrollableSheetController,
                initialChildSize: _min,
                minChildSize: _min,
                maxChildSize: _max,
                expand: false,
                snap: true,
                snapSizes: <double>[
                  _min,
                  _max,
                ],
                builder: (context, scrollController) {
                  return SingleChildScrollView(
                    clipBehavior: Clip.none,
                    physics: const ClampingScrollPhysics(),
                    controller: scrollController,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Container(
                            width: 32,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.outline,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          if (cubit.order?.profitMargin != null) ...[
                            Row(
                              children: [
                                Text(
                                  'Margem',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const Spacer(),
                                Text(
                                  '${cubit.order?.profitMargin?.toStringAsFixed(2).replaceAll('.', ',') ?? '0'}%',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface,
                                          fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                          if (cubit.order?.orderHeader.orderShipping?.price !=
                              null)
                            Row(
                              children: [
                                Text(
                                  'Frete',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const Spacer(),
                                Text(
                                  cubit.order?.orderHeader.orderShipping
                                              ?.price !=
                                          null
                                      ? UtilBrasilFields.obterReal(
                                          cubit.order!.orderHeader
                                              .orderShipping!.price!
                                              .toDouble(),
                                          moeda: true,
                                        )
                                      : 'R\$ 0,00',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface,
                                      ),
                                ),
                              ],
                            ),
                          if ((cubit.order?.totalDiscount ?? 0) != 0)
                            Row(
                              children: [
                                Text(
                                  'Descontos',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const Spacer(),
                                Text(
                                  UtilBrasilFields.obterReal(
                                    (cubit.order?.totalDiscount ?? 0)
                                        .toDouble(),
                                    moeda: true,
                                  ),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface,
                                      ),
                                ),
                              ],
                            ),
                          if (cubit.order?.icmsValue != null) ...[
                            Row(
                              children: [
                                Text(
                                  'Valor ICMS',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const Spacer(),
                                Text(
                                  cubit.order?.icmsValue != null
                                      ? UtilBrasilFields.obterReal(
                                          cubit.order!.icmsValue!.toDouble(),
                                          moeda: true,
                                        )
                                      : 'R\$ 0,00',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface,
                                          fontWeight: FontWeight.normal),
                                ),
                              ],
                            ),
                          ],
                          if (cubit.order?.stValue != null) ...[
                            Row(
                              children: [
                                Text(
                                  'Valor ST',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const Spacer(),
                                Text(
                                  cubit.order?.stValue != null
                                      ? UtilBrasilFields.obterReal(
                                          cubit.order!.stValue!.toDouble(),
                                          moeda: true,
                                        )
                                      : 'R\$ 0,00',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface,
                                          fontWeight: FontWeight.normal),
                                ),
                              ],
                            ),
                          ],
                          Row(
                            children: [
                              Text(
                                'Subtotal',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const Spacer(),
                              Text(
                                cubit.order?.subtotal != null
                                    ? UtilBrasilFields.obterReal(
                                        cubit.order!.subtotal.toDouble(),
                                        moeda: true,
                                      )
                                    : 'R\$ 0,00',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              Positioned(
                child: IgnorePointer(
                  child: Container(
                    color: Theme.of(context).colorScheme.surface,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.translucent,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Total',
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                    const SizedBox(
                                      height: 4,
                                    ),
                                    ProductPriceInfo(
                                      price: (cubit.order?.totalPrice ?? 0),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Positioned(
                bottom: 16,
                right: 16,
                child: OrderWalletAdvanceButton(),
              ),
            ],
          ),
        );
      },
    );
  }
}
