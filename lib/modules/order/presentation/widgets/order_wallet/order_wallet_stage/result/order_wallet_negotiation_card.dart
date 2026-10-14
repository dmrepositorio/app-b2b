// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

// Project imports:
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/subnegotiation.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';

enum OrderWalletNegotiationCardType {
  horizontal,
  vertical,
}

class OrderWalletNegotiationCard extends StatefulWidget {
  final SubNegotiation subNegotiation;
  final VoidCallback onTap;
  final bool isSelected;
  final OrderWalletNegotiationCardType type;

  const OrderWalletNegotiationCard({
    super.key,
    required this.subNegotiation,
    required this.onTap,
    this.isSelected = false,
    this.type = OrderWalletNegotiationCardType.vertical,
  });

  @override
  State<OrderWalletNegotiationCard> createState() =>
      _OrderWalletNegotiationCardState();
}

class _OrderWalletNegotiationCardState
    extends State<OrderWalletNegotiationCard> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderWalletCubit>();
    // log(cubit.selectedNegotiation?.negotiationId.toString() ?? 'null');
    // widget.subNegotiation.negotiations.sort(
    //   (a, b) => int.parse(a.negotiationId).compareTo(
    //     int.parse(b.negotiationId),
    //   ),
    // );
    // widget.subNegotiation.negotiations.forEach((element) {
    //   log('${element.subNegotiationId} - ${element.negotiationId} - ${element.description}');
    // });

    if (widget.type == OrderWalletNegotiationCardType.horizontal) {
      return MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => widget.onTap(),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                // width: 120,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: widget.isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.outline,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          Helpers.mapNegotiationToIcon(
                            widget.subNegotiation.subNegotiationId,
                          ),
                          color: widget.isSelected
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outline,
                        ),
                        const Gap(8),
                        Text(
                          widget.subNegotiation.description,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    fontSize: 16,
                                  ),
                        ),
                      ],
                    ),
                    const Gap(12),
                    AnimatedCrossFade(
                      firstChild: Text(
                        '+ ${widget.subNegotiation.negotiations.length} opções',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 16,
                            ),
                      ),
                      secondChild: !widget.isSelected
                          ? const SizedBox.shrink()
                          : Text(
                              widget.subNegotiation.negotiations
                                  .firstWhere(
                                    (negotiation) =>
                                        negotiation.negotiationId ==
                                        cubit
                                            .selectedNegotiation?.negotiationId,
                                  )
                                  .description,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    fontSize: 16,
                                  ),
                            ),
                      crossFadeState: widget.isSelected
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      duration: const Duration(milliseconds: 300),
                      layoutBuilder: (topChild, topChildKey, bottomChild,
                              bottomChildKey) =>
                          topChild,
                    ),
                  ],
                ),
              ),
              // Positioned(
              //   bottom: -8,
              //   right: -8,
              //   child: Container(
              //     padding: const EdgeInsets.all(6),
              //     decoration: BoxDecoration(
              //       color: Theme.of(context).colorScheme.primary,
              //       borderRadius: BorderRadius.only(
              //         topLeft: Radius.circular(14),
              //         bottomRight: Radius.circular(14),
              //         topRight: Radius.circular(4),
              //         bottomLeft: Radius.circular(4),
              //       ),
              //     ),
              //     child: Icon(
              //       Icons.check_circle_outline_rounded,
              //       size: 20,
              //       color: Theme.of(context).colorScheme.surface,
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () => widget.onTap(),
      child: AnimatedSize(
        curve: Curves.easeInOut,
        duration: const Duration(milliseconds: 300),
        child: Container(
          padding: const EdgeInsets.all(14),
          width: double.infinity,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: widget.isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.outline,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Helpers.mapNegotiationToIcon(
                        widget.subNegotiation.subNegotiationId),
                  ),
                  const SizedBox(
                    width: 16,
                  ),
                  Text(
                    widget.subNegotiation.description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 16,
                        ),
                  ),
                ],
              ),
              if (widget.isSelected) ...[
                const SizedBox(
                  height: 8,
                ),
                const Divider(),
                const SizedBox(
                  height: 8,
                ),
                Text(
                  widget.subNegotiation.negotiations
                      .firstWhere((negotiation) =>
                          negotiation.negotiationId ==
                          cubit.selectedNegotiation?.negotiationId)
                      .description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 16,
                      ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
