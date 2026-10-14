// Flutter imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order/order_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order/order_request_for_help.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:jslabs_theme/themes/theme.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_button.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:jslabs_theme/widgets/primitives/base_card.dart';

class OrderWalletAdvanceButton extends StatelessWidget {
  final double? width;

  const OrderWalletAdvanceButton({super.key, this.width});

  @override
  Widget build(BuildContext context) {
    final OrderWalletCubit cubit = context.read<OrderWalletCubit>();
    return BlocBuilder<OrderWalletCubit, OrderWalletState>(
      builder: (context, state) {
        return (cubit.orderStage == OrderWalletStage.result &&
                cubit.hasClearances &&
                (getIt<MenuCubit>().user?.profile?.isB2B ?? false))
            ? const SizedBox.shrink()
            : Stack(
                clipBehavior: Clip.none,
                children: [
                  SizedBox(
                    width: width ?? MediaQuery.sizeOf(context).width / 2,
                    child: BaseButton(
                      borderRadius: 16,
                      color: cubit.enableToConfirmB2bConditions()
                          ? null
                          : Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                      child: Text(
                        _mapStageToButtonText(stage: cubit.orderStage),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      onPressed: () async {
                        if (!cubit.enableToConfirmB2bConditions()) {
                          cubit.emitWarningToConfirmOrderWithoutPayment();
                          return;
                        }
                        if (state is OrderWalletError) {
                          return;
                        }

                        if (cubit.orderStage == OrderWalletStage.result ||
                            (cubit.orderStage == OrderWalletStage.payment &&
                                (getIt<MenuCubit>().user?.profile?.isB2B ??
                                    false))) {
                          final String title = Helpers.isOrder(
                                  cubit.order?.orderHeader.operation?.id)
                              ? 'Pedido'
                              : 'Orçamento';
                          final isConfirmed = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text('Confirmar $title'),
                              content: Text(
                                  'O ${title.toLowerCase()} será confirmado, após isso não será possível alterar seu conteúdo. Deseja continuar?'),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pop(false);
                                  },
                                  child: const Text('Cancelar'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pop(true);
                                  },
                                  child: const Text('Confirmar'),
                                ),
                              ],
                            ),
                          );

                          if (!(isConfirmed ?? false)) {
                            return;
                          }

                          await cubit.confirmOrder();
                          // getIt<OrdersCubit>().loadOrders();
                          return;
                        } else {
                          cubit.nextStage();
                        }
                      },
                    ),
                  ),
                  if (cubit.hasClearances)
                    Positioned(
                      top: -12,
                      right: -12,
                      child: TooltipTheme(
                        data: const TooltipThemeData(
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.zero,
                          ),
                        ),
                        child: Tooltip(
                          showDuration: const Duration(seconds: 10),
                          triggerMode: MaterialTheme.isCompactScreen(context)
                              ? TooltipTriggerMode.tap
                              : null,
                          richMessage:
                              (getIt<MenuCubit>().user?.profile?.isB2B ?? false)
                                  ? WidgetSpan(
                                      alignment: PlaceholderAlignment.baseline,
                                      baseline: TextBaseline.alphabetic,
                                      child: MouseRegion(
                                        cursor: SystemMouseCursors.click,
                                        child: GestureDetector(
                                          onTap: () {
                                            OrderRequestForHelpWidget
                                                .callOnlyModalHelp(
                                              context,
                                              order: context
                                                  .read<OrderCubit>()
                                                  .order,
                                            );
                                          },
                                          child: Container(
                                            width:
                                                MaterialTheme.isCompactScreen(
                                                        context)
                                                    ? double.infinity
                                                    : 350,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              border: Border(
                                                right: BorderSide(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .primary,
                                                  width: 3,
                                                ),
                                              ),
                                            ),
                                            child: BaseCard(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Flexible(
                                                        child: RichText(
                                                          text: TextSpan(
                                                            children: [
                                                              TextSpan(
                                                                text:
                                                                    'Seu pedido possui liberações pendentes. Entre em contato com seu vendedor ou ',
                                                                style: Theme.of(
                                                                        context)
                                                                    .textTheme
                                                                    .bodyMedium,
                                                              ),
                                                              TextSpan(
                                                                text:
                                                                    'clique aqui para solicitar ajuda!',
                                                                style: Theme.of(
                                                                        context)
                                                                    .textTheme
                                                                    .bodySmall
                                                                    ?.copyWith(
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                    ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                      const Gap(6),
                                                      SvgPicture.asset(
                                                        'assets/images/whatsapp.svg',
                                                        theme: SvgTheme(
                                                          currentColor:
                                                              Theme.of(context)
                                                                  .colorScheme
                                                                  .primary,
                                                        ),
                                                        height: 35,
                                                        width: 35,
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    )
                                  : const WidgetSpan(
                                      alignment: PlaceholderAlignment.baseline,
                                      baseline: TextBaseline.alphabetic,
                                      child: SizedBox.shrink(),
                                    ),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(6),
                            child: Icon(
                              Icons.error_outline_rounded,
                              color: Theme.of(context).colorScheme.surface,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (state is OrderWalletLoading)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: Theme.of(context)
                              .colorScheme
                              .surface
                              .withOpacity(0.1),
                        ),
                      ),
                    ),
                ],
              );
      },
    );
  }

  String _mapStageToButtonText({required OrderWalletStage stage}) {
    if (stage == OrderWalletStage.result ||
        (stage == OrderWalletStage.payment &&
            (getIt<MenuCubit>().user?.profile?.isB2B ?? false))) {
      return 'CONFIRMAR';
    }
    return 'AVANÇAR';
  }
}
