// Dart imports:
import 'dart:developer';

// Flutter imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/presentation/widgets/chat/chat_dialog.dart';
import 'package:app_jspecas/core/presentation/widgets/snack_bar_manager.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_debit_info_widget.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_header/order_header_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_header/order_header_state.dart';
import 'package:jslabs_theme/widgets/primitives/base_overlay_v2.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order/order_request_for_help.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_transform/order_transform_modal.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flash/flash_helper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_circular_loading_indicator.dart';
import 'package:jslabs_theme/widgets/primitives/base_linear_loading_indicator.dart';

import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:app_jspecas/core/routes/app_router.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/routes/so_route_chrome.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order/order_result_card.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_header/order_header_modal.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_advance_button.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_bottomsheet.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/order_wallet_stage_manager.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stepper.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/search_result_list/search_result_list_not_found.dart';

class OrderWalletPage extends StatefulWidget {
  final int? orderId;
  const OrderWalletPage({
    super.key,
    this.orderId,
  });

  @override
  State<OrderWalletPage> createState() => _OrderWalletPageState();
}

class _OrderWalletPageState extends State<OrderWalletPage> {
  late final OrderWalletCubit cubit;
  late final OrdersCubit ordersCubit;

  @override
  void initState() {
    super.initState();

    ordersCubit = context.read<OrdersCubit>();

    cubit = context.read<OrderWalletCubit>();

    if (!cubit.hasOrderInfoLoaded ||
        widget.orderId != cubit.order?.orderHeader.id?.toInt()) {
      cubit.loadOrder(
        orderId: widget.orderId,
        loadOrderInfo: !cubit.hasOrderInfoLoaded,
      );
    }
  }

  Future<bool> _confirmTransformation(BuildContext context) async {
    bool confirm = false;
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Aviso'),
          content: const Text(
              'Ao transformar este orçamento em pedido, o mesmo será confirmado e não poderá ser alterado.'),
          actions: [
            TextButton(
                onPressed: () {
                  confirm = true;
                  Navigator.of(context).pop();
                },
                child: const Text('OK')),
            TextButton(
                onPressed: () {
                  confirm = false;
                  Navigator.of(context).pop();
                },
                child: const Text('Cancelar')),
          ],
        );
      },
    );
    return confirm;
  }

  @override
  Widget build(BuildContext context) {
    final router = GoRouter.of(context);
    final spec = soChromeFor(name: AppRoutes.orderWallet.name);

    return SafeArea(
      top: false,
      child: BlocConsumer<OrderWalletCubit, OrderWalletState>(
        listener: (context, state) async {
          if (state is OrderWalletWarning) {
            context.showFlash<bool>(
              duration: const Duration(seconds: 10),
              builder: (context, controller) {
                return CustomBar(
                  title: state.title,
                  message: state.message,
                  icon: Icons.warning_amber_rounded,
                  controller: controller,
                );
              },
            );
          }
          // if (state is OrderWalletLoaded && !cubit.hasOrderInfoLoaded) {
          //   log('loading order info');
          //   await cubit.loadOrderInfo();
          // }
        },
        builder: (context, state) {
          log('${state.runtimeType}');
          log('Active Order: ${cubit.activeOrder}');

          if (state is OrderWalletConfirmed ||
              (cubit.order?.orderHeader.isConfirmedBySystem ?? false)) {
            String warning = '';

            if (state is OrderWalletConfirmed) {
              warning = state.warning ?? '';
            } else {
              warning = cubit.clearances.isNotEmpty
                  ? 'Pedido confirmado com liberações pendentes'
                  : '';
            }

            return Scaffold(
              backgroundColor: SoColor.background,
              appBar: MaterialTheme.getScreenSize(context) == ScreenSize.compact
                  ? SoHeader(
                      title: spec.title,
                      kind: spec.kind,
                      showBack: Navigator.canPop(context),
                    )
                  : null,
              body: Center(
                child: Container(
                  padding: const EdgeInsets.only(
                    left: 22,
                    right: 22,
                    bottom: 22,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Gap(22),
                      Text(
                        Helpers.isOrder(cubit.order?.orderHeader.operation?.id)
                            ? 'Pedido confirmado!'
                            : 'Orçamento confirmado!',
                        style: const TextStyle(
                          fontFamily: soFontFamily,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -.3,
                          color: SoColor.ink,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      LottieBuilder.asset(
                        'assets/animations/confirm_order.json',
                        height: 200,
                        repeat: false,
                      ),
                      if (warning.isNotEmpty) ...[
                        const Gap(16),
                        SoNotice(
                          icon: Icons.warning_amber_rounded,
                          text: 'Atenção: $warning',
                        ),
                      ],
                      const Gap(16),
                      ConstrainedBox(
                        constraints: MaterialTheme.getScreenSize(context) ==
                                ScreenSize.compact
                            ? const BoxConstraints()
                            : const BoxConstraints(
                                maxWidth: 400,
                              ),
                        child: SoButton(
                          label: 'Voltar',
                          onPressed: () {
                            cubit.clearOrder();
                            router.goToRoute(AppRoutes.orders);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          if ((cubit.activeOrder == null) || state is OrderWalletInitial) {
            return Stack(
              children: [
                Scaffold(
                  backgroundColor: SoColor.background,
                  appBar:
                      MaterialTheme.getScreenSize(context) == ScreenSize.compact
                          ? SoHeader(
                              title: spec.title,
                              kind: spec.kind,
                              showBack: Navigator.canPop(context),
                            )
                          : null,
                  body: SizedBox(
                    width: double.infinity,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SearchResultListNotFound(
                          message: 'Nenhum pedido encontrado',
                        ),
                        const Gap(16),
                        BlocBuilder<OrderHeaderCubit, OrderHeaderState>(
                            builder: (context, state) {
                          return IntrinsicWidth(
                            child: SoButton(
                              label: 'Criar novo pedido',
                              loading: state is OrderHeaderLoading,
                              onPressed: () async {
                                if (getIt<MenuCubit>().user?.profile?.isB2B ??
                                    false) {
                                  if (state is! OrderHeaderLoading) {
                                    final cubitOrderHeader =
                                        getIt<OrderHeaderCubit>();

                                    await cubitOrderHeader.createOrderHeader(
                                      onOrderHeaderCreated: () {
                                        getIt<OrderHeaderCubit>().stopLoading();
                                        getIt<OrdersCubit>()
                                          ..resetPageAndOrders()
                                          ..loadOrders();
                                      },
                                      onError: (error) {
                                        SnackBarManager.show(
                                          context,
                                          message: error.message,
                                        );
                                      },
                                    );
                                  }
                                } else {
                                  await OrderHeaderModal.show(context);
                                }
                                await cubit.loadOrder(
                                  orderId: cubit.activeOrder?.id,
                                  loadOrderInfo: true,
                                );

                                if (cubit.activeOrder != null) {
                                  router.pushRouteReplacement(
                                    AppRoutes.orderWallet,
                                    pathParameters: {
                                      'id': cubit.activeOrder!.id.toString(),
                                    },
                                  );
                                }
                              },
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                state is OrderWalletLoading && !state.isRefreshing
                    ? Positioned.fill(
                        child: Container(
                          color: Colors.black.withOpacity(0.1),
                          child: const BaseCircularLoadingIndicator(),
                        ),
                      )
                    : const SizedBox.shrink(),
              ],
            );
          }

          return Stack(
            children: [
              PopScope(
                onPopInvokedWithResult: (didPop, result) async {
                  if (didPop) {
                    if (state is OrderWalletConfirmed) {
                      await cubit.clearOrder(confirm: true);
                    }
                  }
                },
                child: Scaffold(
                    backgroundColor: SoColor.background,
                    floatingActionButton:
                        (MaterialTheme.getScreenSize(context) !=
                                    ScreenSize.compact &&
                                (getIt<MenuCubit>().user?.profile?.isB2B ??
                                    false))
                            ? OrderRequestForHelpWidget(
                                order: cubit.order,
                              )
                            : null,
                    appBar: (MaterialTheme.getScreenSize(context) !=
                            ScreenSize.compact)
                        ? null
                        : SoHeader(
                            title: cubit.orderTitle,
                            kind: spec.kind,
                            showBack: true,
                            onBack: () async {
                              if (state is OrderWalletConfirmed) {
                                await cubit.clearOrder(confirm: true);
                              } else {
                                router.pop();
                              }
                            },
                            // Ações em widget (menu, botão desabilitado): o
                            // SoHeaderAction só cobre um toque simples.
                            mark: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: (cubit.user?.profile?.isB2B ?? false)
                                  ? [
                                      IconButton(
                                        disabledColor: SoColor.neutral400,
                                        color: SoColor.primary,
                                        icon: const Icon(
                                          Icons.delete_forever_outlined,
                                        ),
                                        onPressed: () async {
                                          await _onDelete(context);
                                        },
                                      ),
                                      MenuAnchor(
                                        builder: (context, controller, child) {
                                          return IconButton(
                                            color: SoColor.primary,
                                            iconSize: 22,
                                            icon: const Icon(
                                              Icons.more_vert_rounded,
                                            ),
                                            onPressed: () {
                                              if (controller.isOpen) {
                                                controller.close();
                                              } else {
                                                controller.open();
                                              }
                                            },
                                          );
                                        },
                                        menuChildren: [
                                          MenuItemButton(
                                            leadingIcon: SvgPicture.asset(
                                              'assets/images/whatsapp.svg',
                                              height: 20,
                                              width: 20,
                                              theme: const SvgTheme(
                                                currentColor: SoColor.primary,
                                              ),
                                            ),
                                            child: const Text('Preciso de Ajuda'),
                                            onPressed: () {
                                              OrderRequestForHelpWidget
                                                  .callOnlyModalHelp(
                                                context,
                                                order: cubit.order,
                                              );
                                            },
                                          ),
                                          MenuItemButton(
                                            leadingIcon: const Icon(
                                              Icons.chat_outlined,
                                              weight: 18,
                                              color: SoColor.primary,
                                            ),
                                            child:
                                                const Text('Assistente Virtual'),
                                            onPressed: () {
                                              ChatDialog.show(context);
                                            },
                                          ),
                                        ],
                                      ),
                                    ]
                                  : [
                                      IconButton(
                                        disabledColor: SoColor.neutral400,
                                        color: SoColor.primary,
                                        icon: const Icon(
                                          Icons.delete_forever_outlined,
                                        ),
                                        onPressed: () async {
                                          await _onDelete(context);
                                        },
                                      ),
                                      IconButton(
                                        disabledColor: SoColor.neutral400,
                                        onPressed: cubit.order == null
                                            ? null
                                            : () async {
                                                await _onClear(context);
                                              },
                                        icon: const Icon(
                                          Icons.remove_shopping_cart_outlined,
                                          color: SoColor.primary,
                                          size: 24,
                                        ),
                                      ),
                                      if (!(cubit.order?.orderHeader.isOrder ??
                                          false))
                                        MenuAnchor(
                                            builder:
                                                (context, controller, child) {
                                              return IconButton(
                                                color: SoColor.primary,
                                                iconSize: 22,
                                                icon: const Icon(
                                                  Icons.more_vert_rounded,
                                                ),
                                                onPressed: () {
                                                  if (controller.isOpen) {
                                                    controller.close();
                                                  } else {
                                                    controller.open();
                                                  }
                                                },
                                              );
                                            },
                                            menuChildren: [
                                              MenuItemButton(
                                                leadingIcon: const Icon(
                                                  Icons.note_add_outlined,
                                                  color: SoColor.primary,
                                                ),
                                                child: const Text('Gerar Pedido'),
                                                onPressed: () async {
                                                  if (!(await _confirmTransformation(
                                                      context))) {
                                                    return;
                                                  }
                                                  if (context.mounted &&
                                                      cubit.order?.orderHeader
                                                              .id !=
                                                          null) {
                                                    OrderTransformModal.show(
                                                      context,
                                                      orderId: cubit
                                                          .order!.orderHeader.id!,
                                                      confirm: true,
                                                      onTransformed: () {
                                                        context.pop();
                                                        cubit.clearOrder(
                                                          confirm: true,
                                                        );
                                                      },
                                                    );
                                                  }
                                                },
                                              ),
                                            ]),
                                    ],
                            ),
                          ),
                    body: BaseLinearLoadingIndicatorWrapper(
                      isLoading: state is OrderWalletLoading &&
                          !state.isRefreshing &&
                          MaterialTheme.getScreenSize(context) !=
                              ScreenSize.compact,
                      child: Container(
                        padding: const EdgeInsets.only(
                          // left: 22,
                          // right: 22,
                          bottom: 22,
                        ),
                        width: double.infinity,
                        child: RefreshIndicator(
                          triggerMode: RefreshIndicatorTriggerMode.onEdge,
                          onRefresh: () async {
                            await cubit.loadOrder(
                              orderId: widget.orderId,
                              searchClearances:
                                  cubit.orderStage == OrderWalletStage.result,
                              refresh: true,
                            );
                          },
                          child: Column(
                            children: [
                              if (MaterialTheme.getScreenSize(context) !=
                                  ScreenSize.compact) ...[
                                const Gap(22),
                                IgnorePointer(
                                  ignoring: state is OrderWalletLoading,
                                  child: OrderWalletStepper(
                                    actions: (cubit.user?.profile?.isB2B ??
                                            false)
                                        ? [
                                            SoButton(
                                              icon:
                                                  Icons.delete_forever_outlined,
                                              label: 'Excluir',
                                              variant:
                                                  SoButtonVariant.secondary,
                                              height: 40,
                                              onPressed: () async =>
                                                  await _onDelete(context),
                                            ),
                                          ]
                                        : [
                                            SoButton(
                                              icon: Icons
                                                  .remove_shopping_cart_outlined,
                                              label: 'Limpar',
                                              variant:
                                                  SoButtonVariant.secondary,
                                              height: 40,
                                              onPressed: () async =>
                                                  await _onClear(context),
                                            ),
                                            const Gap(8),
                                            SoButton(
                                              icon:
                                                  Icons.delete_forever_outlined,
                                              label: 'Excluir',
                                              variant:
                                                  SoButtonVariant.secondary,
                                              height: 40,
                                              onPressed: () async =>
                                                  await _onDelete(context),
                                            ),
                                            if (!(cubit.order?.orderHeader
                                                    .isOrder ??
                                                false)) ...[
                                              const Gap(8),
                                              Tooltip(
                                                message:
                                                    'Esta ação irá transformar o orçamento em um pedido',
                                                child: BaseOverlayV2(
                                                  builder: (context, controller,
                                                      child) {
                                                    return SoButton(
                                                      icon: Icons
                                                          .note_add_outlined,
                                                      label: 'Gerar Pedido',
                                                      variant: SoButtonVariant
                                                          .secondary,
                                                      height: 40,
                                                      onPressed: () async {
                                                        if (!(await _confirmTransformation(
                                                            context))) {
                                                          return;
                                                        }

                                                        if (context.mounted &&
                                                            MaterialTheme
                                                                    .getScreenSize(
                                                                        context) !=
                                                                ScreenSize
                                                                    .compact) {
                                                          if (controller
                                                              .isOpen) {
                                                            controller.close();
                                                          } else {
                                                            controller.open();
                                                          }
                                                          return;
                                                        }
                                                      },
                                                    );
                                                  },
                                                  overlayChildren: [
                                                    OrderTransformModal(
                                                      orderId: num.parse(widget
                                                          .orderId
                                                          .toString()),
                                                      confirm: true,
                                                      onTransformed: () {
                                                        context.pop();
                                                        cubit.clearOrder(
                                                          confirm: true,
                                                        );
                                                      },
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ],
                                  ),
                                ),
                              ],
                              Expanded(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: SingleChildScrollView(
                                        physics:
                                            const AlwaysScrollableScrollPhysics(),
                                        controller: cubit.scrollController,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          // mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (MaterialTheme.getScreenSize(
                                                    context) ==
                                                ScreenSize.compact) ...[
                                              const Gap(22),
                                              const OrderWalletStepper(),
                                              // Gap(18),
                                            ],
                                            const Padding(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 22,
                                              ),
                                              child: OrderWalletStageManager(),
                                            ),
                                            const Gap(40),
                                          ],
                                        ),
                                      ),
                                    ),
                                    if (MaterialTheme.getScreenSize(context) !=
                                        ScreenSize.compact) ...[
                                      Expanded(
                                        child: SingleChildScrollView(
                                          child: Column(
                                            children: [
                                              OrderResultCard(
                                                order: cubit.order,
                                              ),
                                              const Gap(22),
                                              const OrderWalletAdvanceButton(
                                                width: double.infinity,
                                              ),
                                              const Gap(22),
                                              BlocBuilder<OrderWalletCubit,
                                                      OrderWalletState>(
                                                  builder: (context, state) {
                                                return (state
                                                        is OrderWalletLoading)
                                                    ? const SizedBox.shrink()
                                                    : const CustomerDebitInfoWidget();
                                              }),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const Gap(22),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        /* !cubit.hasProducts
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Nenhum produto adicionado',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.headlineMedium,
                                ),
                                const SizedBox(
                                  height: 16,
                                ),
                                SizedBox(
                                  width: MediaQuery.of(context).size.width / 2,
                                  child: BaseButton(
                                    borderRadius: 16,
                                    onPressed: () {
                                      router.pop();
                                    },
                                    child: Text(
                                      'Voltar',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : SingleChildScrollView(
                              controller: cubit.scrollController,
                              child: const Column(
                                // mainAxisSize: MainAxisSize.min,
                                children: [
                                  OrderWalletStepper(),
                                  SizedBox(
                                    height: 18,
                                  ),
                                  OrderWalletStageManager(),
                                ],
                              ),
                            ), */
                      ),
                    ),
                    bottomSheet: MaterialTheme.getScreenSize(context) ==
                            ScreenSize.compact
                        ? Visibility(
                            visible: !cubit.isEditing,
                            child: const OrderWalletBottomSheet(),
                          )
                        : null),
              ),
              //TODO: test on smaller devices
              // state is OrderWalletLoading && !state.isRefreshing
              //     ? Positioned(
              //         top: 49,
              //         left: 16,
              //         child: GestureDetector(
              //           onTap: () {
              //             Navigator.of(context).pop();
              //           },
              //           child: const Icon(
              //             Icons.arrow_back,
              //             color: SoColor.primary,
              //           ),
              //         ),
              //       )
              //     : const SizedBox.shrink(),
              state is OrderWalletLoading &&
                      !state.isRefreshing &&
                      MaterialTheme.getScreenSize(context) == ScreenSize.compact
                  ? Positioned.fill(
                      child: Container(
                        color: Colors.black.withOpacity(0.1),
                        child: const BaseCircularLoadingIndicator(),
                      ),
                    )
                  : const SizedBox.shrink(),
            ],
          );
        },
      ),
    );
  }

  Future<void> _onClear(BuildContext context) async {
    final router = GoRouter.of(context);
    final String title = Helpers.isOrder(cubit.order?.orderHeader.operation?.id)
        ? 'pedido'
        : 'orçamento';
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Limpar $title'),
        content: Text(
          'Tem certeza que deseja limpar o $title?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              await cubit.clearOrder(
                onCleared: () {
                  if (kIsWeb) {
                    router.pushRouteReplacement(
                      AppRoutes.orderWalletEmpty,
                    );
                  }
                },
              );
              ordersCubit.loadOrders();

              if (!context.mounted) return;

              while (router.canPop()) {
                router.pop();
              }

              GoRouter.of(context).goNamed(AppRoutes.orders.name);
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  Future<void> _onDelete(BuildContext context) async {
    final String title = Helpers.isOrder(cubit.order?.orderHeader.operation?.id)
        ? 'pedido'
        : 'orçamento';

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Excluir $title'),
        content: Text(
          'Tem certeza que deseja excluir o $title?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              getIt<GoRouter>().pop();

              await cubit.removeOrder();

              while (getIt<GoRouter>().canPop()) {
                getIt<GoRouter>().pop();
              }

              getIt<GoRouter>().goNamed(AppRoutes.orders.name);
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }
}
