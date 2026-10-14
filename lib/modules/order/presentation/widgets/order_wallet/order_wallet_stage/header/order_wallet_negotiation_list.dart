// Flutter imports:
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_overlay.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/result/order_wallet_negotiation_card.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/result/order_wallet_negotiation_card_shimmer.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/result/order_wallet_subnegotiation_modal.dart';

class OrderWalletNegotiationList extends StatelessWidget {
  final double? height;

  const OrderWalletNegotiationList({super.key, this.height});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderWalletCubit>();
    return BlocBuilder<OrderWalletCubit, OrderWalletState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SelectableText(
              'Tipo de Negociação',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
            ),
            const Gap(8),
            if (state is OrderWalletLoading)
              SizedBox(
                height: height ?? 140,
                child: const OrderWalletNegotiationCardShimmer(
                  itemCount: 6,
                ),
              )
            else
              cubit.subNegotiations.isEmpty
                  ? Center(
                      child: Column(
                        children: [
                          Helpers.refreshButton(
                            context,
                            () async => cubit.loadOrderInfo(),
                          ),
                        ],
                      ),
                    )
                  : SizedBox(
                      height: height ?? 140,
                      child: ListView.separated(
                        shrinkWrap: true,
                        scrollDirection: Axis.horizontal,
                        itemCount: cubit.subNegotiations.length,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        itemBuilder: (context, index) {
                          return BaseOverlay(
                            overlayChild: OrderWalletSubNegotiationModal(
                              negotiations: cubit.subNegotiations
                                  .elementAt(index)
                                  .negotiations
                                  .toList()
                                ..sort((a, b) =>
                                    a.description.compareTo(b.description)),
                            ),
                            dropdownWidth: 400,
                            overlayPosition: OverlayPosition.right,
                            child: OrderWalletNegotiationCard(
                              subNegotiation:
                                  cubit.subNegotiations.elementAt(index),
                              onTap: () async {
                                if (MaterialTheme.getScreenSize(context) !=
                                    ScreenSize.compact) {
                                  return;
                                }

                                final sortedNegotiations = cubit.subNegotiations
                                    .elementAt(index)
                                    .negotiations
                                    .toList()
                                  ..sort((a, b) =>
                                      a.description.compareTo(b.description));

                                await showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  isDismissible: true,
                                  showDragHandle: true,
                                  enableDrag: true,
                                  builder: (context) =>
                                      OrderWalletSubNegotiationModal(
                                    negotiations: sortedNegotiations,
                                  ),
                                );

                                cubit.subNegotiationSearchController.clear();
                              },
                              isSelected: cubit.subNegotiations
                                      .elementAt(index)
                                      .subNegotiationId ==
                                  cubit.selectedNegotiation?.subNegotiationId,
                              type: OrderWalletNegotiationCardType.horizontal,
                            ),
                          );
                        },
                        separatorBuilder: (context, index) => const Gap(16),
                      ),
                    ),
          ],
        );
      },
    );
  }
}
