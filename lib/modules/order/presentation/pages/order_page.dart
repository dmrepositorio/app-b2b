// Flutter imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/presentation/widgets/chat/chat_dialog.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:checkout/module/status_payment/presentation/pages/status_payment_page.dart';
import 'package:jslabs_theme/widgets/primitives/base_overlay_v2.dart';

import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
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

// Project imports:
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/routes/so_route_chrome.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/clearance/presentation/widgets/clearance_card.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order/order_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order/order_state.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order/order_customer_section.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order/order_general_information_section.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order/order_result_card.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order/order_shipping_section.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/items/order_wallet_item_card.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/items/order_wallet_items_table/order_wallet_items_table.dart';

class OrderPage extends StatefulWidget {
  final int orderId;
  final int clearancesLength;

  const OrderPage({
    super.key,
    required this.orderId,
    this.clearancesLength = 0,
  });

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage>
    with SingleTickerProviderStateMixin {
  late final OrderCubit orderCubit;
  bool _isLoadingDownloadBoleto = false;

  @override
  void initState() {
    super.initState();

    orderCubit = context.read<OrderCubit>()
      ..loadOrder(
        orderId: widget.orderId,
        clearancesLength: widget.clearancesLength,
      );
  }

  void _loadingDownloadBoleto() {
    setState(() {
      _isLoadingDownloadBoleto = !_isLoadingDownloadBoleto;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: BlocConsumer<OrderCubit, OrderState>(
        listener: (context, state) {
          if (state is OrderError) {
            context.showFlash<bool>(
              duration: const Duration(seconds: 10),
              builder: (context, controller) {
                return CustomBar(
                  title: 'Erro',
                  message: state.message,
                  icon: Icons.warning_amber_rounded,
                  controller: controller,
                );
              },
            );
          }
        },
        builder: (context, state) {
          return PopScope(
            canPop: true,
            onPopInvokedWithResult: (didPop, result) {
              if (didPop && kIsWeb) {
                //TALVEZ DE PROBLEMA AO VOLTAR PARA A PÁGINA DE PEDIDOS
                context.goNamed(AppRoutes.completedOrders.name);
              }
            },
            child: Scaffold(
              backgroundColor: SoColor.background,
              floatingActionButton:
                  (MaterialTheme.getScreenSize(context) != ScreenSize.compact &&
                          (getIt<MenuCubit>().user?.profile?.isB2B ?? false))
                      ? OrderRequestForHelpWidget(
                          order: orderCubit.order,
                        )
                      : null,
              appBar: MaterialTheme.getScreenSize(context) != ScreenSize.compact
                  ? null
                  : SoHeader(
                      kind: soChromeFor(name: AppRoutes.orderDetails.name).kind,
                      showBack: Navigator.canPop(context),
                      // O botão do menu tem 48 de altura: sem voltar, a altura
                      // calculada (título de 26) estoura.
                      height: 71,
                      title: state is OrderLoading && state.showMainLoader
                          ? 'Carregando...'
                          : Helpers.isOrder(
                                  orderCubit.order?.orderHeader.operation?.id)
                              ? 'Pedido ${widget.orderId}'
                              : 'Orçamento ${widget.orderId}',
                      // Menu de ações no lugar das ações do topo: SoHeaderAction
                      // só abre um toque, e aqui é uma lista de opções.
                      mark: MenuAnchor(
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
                            if ((orderCubit
                                        .order?.orderHeader.canUpdateToOrder ??
                                    false) &&
                                !(getIt<MenuCubit>().user?.profile?.isB2B ??
                                    false))
                              MenuItemButton(
                                leadingIcon: Icon(
                                  Icons.note_add_outlined,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                child: const Text('Gerar Pedido'),
                                onPressed: () async {
                                  OrderTransformModal.show(
                                    context,
                                    orderId: widget.orderId,
                                    onTransformed: () {
                                      context.pop();
                                      orderCubit.loadOrder(
                                        orderId: widget.orderId,
                                      );
                                    },
                                  );
                                },
                              ),
                            if ((getIt<MenuCubit>().user?.profile?.isB2B ??
                                false)) ...[
                              MenuItemButton(
                                leadingIcon: SvgPicture.asset(
                                  'assets/images/whatsapp.svg',
                                  height: 20,
                                  width: 20,
                                  theme: SvgTheme(
                                    currentColor:
                                        Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                                child: const Text('Preciso de Ajuda'),
                                onPressed: () {
                                  OrderRequestForHelpWidget.callOnlyModalHelp(
                                    context,
                                    order: orderCubit.order,
                                  );
                                },
                              ),
                              MenuItemButton(
                                leadingIcon: Icon(
                                  Icons.chat_outlined,
                                  weight: 18,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                child: const Text('Assistente Virtual'),
                                onPressed: () {
                                  ChatDialog.show(context);
                                },
                              ),
                            ],
                            if (orderCubit
                                    .order?.orderHeader.isConfirmedBySystem ??
                                false)
                              MenuItemButton(
                                leadingIcon: Icon(
                                  Icons.share_outlined,
                                  weight: 20,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                child: const Text('Baixar PDF'),
                                onPressed: () async {
                                  if (orderCubit.clearances.isEmpty &&
                                      state is! OrderLoading) {
                                    await orderCubit
                                        .shareOrderPdf(widget.orderId);
                                  }
                                },
                              ),
                            if (orderCubit.order?.orderHeader.nfeId != null &&
                                (orderCubit.order?.orderHeader.nfeAvailable ??
                                    false))
                              MenuItemButton(
                                leadingIcon: Icon(
                                  Icons.receipt_long_rounded,
                                  weight: 20,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                onPressed: (orderCubit.clearances.isEmpty &&
                                        state is! OrderLoading)
                                    ? () async {
                                        await orderCubit.sharePdfNfe(
                                            nfeId: orderCubit
                                                .order!.orderHeader.nfeId!);
                                      }
                                    : null,
                                child: const Text('Baixar NFe'),
                              ),
                          ],
                        ),
                    ),
              body: Container(
                padding: const EdgeInsets.only(
                  left: 22,
                  right: 22,
                ),
                width: double.infinity,
                child: Builder(
                  builder: (context) {
                    if (state is OrderLoading && state.showMainLoader) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }
                    return RefreshIndicator(
                      triggerMode: RefreshIndicatorTriggerMode.onEdge,
                      onRefresh: () async {
                        await orderCubit.loadOrder(
                          orderId: widget.orderId,
                          clearancesLength: widget.clearancesLength,
                        );
                      },
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Flexible(
                            fit: MaterialTheme.getScreenSize(context) ==
                                    ScreenSize.compact
                                ? FlexFit.tight
                                : FlexFit.loose,
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Gap(22),
                                if (MaterialTheme.getScreenSize(context) !=
                                    ScreenSize.compact) ...[
                                  SizedBox(
                                    width: double.infinity,
                                    child: Row(
                                      children: [
                                        SelectableText(
                                          Helpers.isOrder(orderCubit.order
                                                  ?.orderHeader.operation?.id)
                                              ? 'Pedido ${widget.orderId}'
                                              : 'Orçamento ${widget.orderId}',
                                          style: const TextStyle(
                                            fontFamily: soFontFamily,
                                            fontSize: 26,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: -.3,
                                            color: SoColor.ink,
                                          ),
                                        ),
                                        const Gap(8),
                                        AnimatedRotation(
                                          alignment: Alignment.center,
                                          duration:
                                              const Duration(milliseconds: 300),
                                          turns: state is OrderLoading ? -1 : 0,
                                          child: IconButton(
                                            icon: const Icon(
                                              Icons.replay_rounded,
                                            ),
                                            onPressed: () async {
                                              if (state is OrderLoading) {
                                                return;
                                              }
                                              await orderCubit.loadOrder(
                                                orderId: widget.orderId,
                                              );
                                            },
                                          ),
                                        ),
                                        const Spacer(),
                                        if ((orderCubit.order?.orderHeader
                                                    .isConfirmedBySystem ??
                                                false) &&
                                            !(getIt<MenuCubit>()
                                                    .user
                                                    ?.profile
                                                    ?.isB2B ??
                                                false))
                                          SoButton(
                                            icon: Icons.download_rounded,
                                            label: 'Baixar PDF',
                                            variant: SoButtonVariant.secondary,
                                            height: 40,
                                            onPressed: (orderCubit
                                                        .clearances.isEmpty &&
                                                    state is! OrderLoading)
                                                ? () async {
                                                    return await orderCubit
                                                        .shareOrderPdf(
                                                            widget.orderId);
                                                  }
                                                : null,
                                          ),
                                        const Gap(8),
                                        if (orderCubit
                                                    .order?.orderHeader.nfeId !=
                                                null &&
                                            (orderCubit.order?.orderHeader
                                                    .nfeAvailable ??
                                                false))
                                          SoButton(
                                            icon: Icons.receipt_long_rounded,
                                            label: 'Baixar NFe',
                                            variant: SoButtonVariant.secondary,
                                            height: 40,
                                            onPressed: (orderCubit
                                                        .clearances.isEmpty &&
                                                    state is! OrderLoading)
                                                ? () async {
                                                    await orderCubit
                                                        .sharePdfNfe(
                                                            nfeId: orderCubit
                                                                .order!
                                                                .orderHeader
                                                                .nfeId!);
                                                  }
                                                : null,
                                          ),
                                        if ((orderCubit.order?.orderHeader
                                                    .canUpdateToOrder ??
                                                false) &&
                                            !(getIt<MenuCubit>()
                                                    .user
                                                    ?.profile
                                                    ?.isB2B ??
                                                false)) ...[
                                          const Gap(8),
                                          Tooltip(
                                            message:
                                                'Esta ação irá transformar o orçamento em um pedido',
                                            child: BaseOverlayV2(
                                              builder:
                                                  (context, controller, child) {
                                                return SoButton(
                                                  icon: Icons.note_add_outlined,
                                                  label: 'Gerar Pedido',
                                                  variant:
                                                      SoButtonVariant.secondary,
                                                  height: 40,
                                                  onPressed: () async {
                                                    if (MaterialTheme
                                                            .getScreenSize(
                                                                context) !=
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
                                                      orderId: widget.orderId,
                                                      onTransformed: () {
                                                        context.pop();
                                                      },
                                                    );
                                                  },
                                                );
                                              },
                                              overlayChildren: [
                                                OrderTransformModal(
                                                  orderId: widget.orderId,
                                                  onTransformed: () {
                                                    orderCubit.loadOrder(
                                                      orderId: widget.orderId,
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
                                  const Gap(16),
                                ],
                                Expanded(
                                  child: DefaultTabController(
                                    length: 2,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const TabBar(
                                          indicatorSize:
                                              TabBarIndicatorSize.tab,
                                          labelColor: SoColor.primary,
                                          unselectedLabelColor: SoColor.muted,
                                          indicatorColor: SoColor.primary,
                                          dividerColor: SoColor.border,
                                          tabs: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                    Icons.article_rounded),
                                                Gap(8),
                                                Text(
                                                  'Resumo',
                                                  style: TextStyle(
                                                    fontFamily: soFontFamily,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                    Icons.payment_rounded),
                                                Gap(8),
                                                Text(
                                                  'Pagamentos',
                                                  style: TextStyle(
                                                    fontFamily: soFontFamily,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        const Gap(16),
                                        Expanded(
                                          child: TabBarView(
                                            children: [
                                              _resumeTab(),
                                              _paymentTab(),
                                            ],
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (MaterialTheme.getScreenSize(context) !=
                              ScreenSize.compact) ...[
                            const Gap(22),
                            Expanded(
                              flex: 1,
                              child: Column(
                                children: [
                                  const Gap(22),
                                  OrderResultCard(
                                    order: orderCubit.order,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _resumeTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          if (orderCubit.clearances.isNotEmpty) ...[
            const SizedBox(
              width: double.infinity,
              child: SoSectionLabel('Liberações'),
            ),
            const Gap(8),
            SizedBox(
              height: 170,
              width: double.infinity,
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: orderCubit.clearances.length,
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, index) {
                  return SizedBox(
                    width: 340,
                    child: ClearanceCard(
                      clearance: orderCubit.clearances[index],
                    ),
                  );
                },
                separatorBuilder: (context, index) => const Gap(16),
              ),
            ),
            const Gap(16),
          ],
          OrderGeneralInformationSection(
            order: orderCubit.order,
          ),
          OrderCustomerSection(
            order: orderCubit.order,
          ),
          OrderShippingSection(
            order: orderCubit.order,
          ),
          if ((orderCubit.order?.items.length ?? 0) > 0) ...[
            const SizedBox(
              width: double.infinity,
              child: SoSectionLabel('Itens'),
            ),
            const Gap(8),
            if (MaterialTheme.getScreenSize(context) != ScreenSize.compact)
              OrderWalletItemsTable(
                isReadOnly: true,
                items: orderCubit.order!.items,
              )
            else
              AspectRatio(
                aspectRatio: 1,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    shrinkWrap: true,
                    itemCount: orderCubit.order!.items.length,
                    itemBuilder: (context, index) {
                      final item = orderCubit.order!.items[index];
                      return OrderWalletItemCard(
                        orderItem: item,
                        type: OrderWalletItemCardType.vertical,
                      );
                    },
                    separatorBuilder: (context, index) => const Gap(16),
                  ),
                ),
              ),
          ],
          if (MaterialTheme.getScreenSize(context) == ScreenSize.compact) ...[
            const Gap(16),
            OrderResultCard(
              order: orderCubit.order,
            ),
          ],
          const Gap(22),
          if (MaterialTheme.getScreenSize(context) == ScreenSize.compact)
            const Gap(80),
        ],
      ),
    );
  }

  Widget _paymentTab() {
    return SingleChildScrollView(
      child: StatusPaymentPage(
        orderId: (orderCubit.order?.orderHeader.id ?? 00).toInt(),
        customerName: orderCubit.order?.orderHeader.customer?.name ?? '',
        storeName: orderCubit.order?.orderHeader.company?.fantasyName ?? '',
        autoRequestStatus: false,
        onPaymentPaid: (isPaid) {},
        onPaymentFailed: () {
          getIt<OrderWalletCubit>().onFailedPayment();
        },
        onAccessPagePayment: (url) {
          getIt<OrderWalletCubit>().onRequestOpenPaymentUrl(url);
        },
        onDownloadRequest: (urlDownload) async {
          _loadingDownloadBoleto();
          await getIt<OrderWalletCubit>().sharePdfBoletoPDF(urlDownload);
          _loadingDownloadBoleto();
        },
        isLoadingDownload: _isLoadingDownloadBoleto,
      ),
    );
  }
}
