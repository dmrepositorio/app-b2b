// Flutter imports:

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

// Project imports:

import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/negotiation.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/result/order_wallet_negotiation_shimmer.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class OrderWalletSubNegotiationModal extends StatelessWidget {
  final List<Negotiation> negotiations;

  const OrderWalletSubNegotiationModal({
    super.key,
    required this.negotiations,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderWalletCubit>();
    final router = GoRouter.of(context);
    return BlocBuilder<OrderWalletCubit, OrderWalletState>(
      builder: (context, state) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: BaseModalBottomSheet(
            title: negotiations.first.subNegotiationDescription,
            icon: Helpers.mapNegotiationToIcon(
                negotiations.first.subNegotiationId),
            topPadding:
                MaterialTheme.getScreenSize(context) != ScreenSize.compact,
            child: (state is OrderWalletLoading && state.showLoading)
                ? const Center(
                    child: OrderWaleltNegotiationShimmer(
                      itemCount: 5,
                    ),
                  )
                : SizedBox(
                    height: negotiations.length > 5
                        ? MediaQuery.of(context).size.height / 2.5
                        : null,
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: negotiations.length,
                      itemBuilder: (context, index) {
                        return MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () async {
                              Negotiation negotiation = negotiations[index];

                              cubit.selectNegotiation(
                                negotiation: negotiation,
                              );
                              if (MaterialTheme.getScreenSize(context) ==
                                  ScreenSize.compact) {
                                router.pop();
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: cubit.selectedNegotiation != null &&
                                          cubit.selectedNegotiation!
                                                  .negotiationId ==
                                              negotiations[index].negotiationId
                                      ? Theme.of(context).colorScheme.primary
                                      : Theme.of(context).colorScheme.outline,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      "${negotiations[index].negotiationId} - ${negotiations[index].description}",
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ),
                                  if (cubit.selectedNegotiation != null &&
                                      cubit.selectedNegotiation!
                                              .negotiationId ==
                                          negotiations[index]
                                              .negotiationId) ...[
                                    Icon(
                                      Icons.check_circle_outline_rounded,
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      separatorBuilder: (context, index) {
                        return const SizedBox(
                          height: 16,
                        );
                      },
                    ),
                  ),
          ),
        );
      },
    );
  }
}
