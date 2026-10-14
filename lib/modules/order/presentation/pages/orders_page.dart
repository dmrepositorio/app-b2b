// Dart imports:
import 'dart:developer';

// Flutter imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/presentation/widgets/button/return_to_top_button.dart';
import 'package:app_jspecas/core/presentation/widgets/snack_bar_manager.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_header/order_header_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_header/order_header_state.dart';
import 'package:jslabs_theme/widgets/primitives/base_circular_loading_indicator.dart';
import 'package:jslabs_theme/widgets/primitives/base_overlay.dart';
import 'package:app_jspecas/core/routes/app_router.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/orders/order_filter_modal.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/orders/orders_list.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/orders/orders_sort_modal.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flash/flash_helper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_error_refresh_display.dart';
import 'package:jslabs_theme/widgets/primitives/base_linear_loading_indicator.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_states.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_header/order_header_modal.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/orders/order_listing_card_shimmer.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/search_result_list/search_result_list_not_found.dart';

enum OrdersPageType {
  pending,
  completed,
}

extension OrdersPageTypeExtension on OrdersPageType {
  String get value {
    switch (this) {
      case OrdersPageType.pending:
        return 'pending';
      case OrdersPageType.completed:
        return 'completed';
    }
  }
}

class OrdersPage extends StatefulWidget {
  const OrdersPage({Key? key, this.type}) : super(key: key);

  final OrdersPageType? type;

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  late final OrdersCubit cubit;
  String? selectedSortOption;
  @override
  void initState() {
    super.initState();
    cubit = context.read<OrdersCubit>();
    cubit.setOrdersPageType(
      widget.type ?? OrdersPageType.completed,
      loadOrder: cubit.orders.isEmpty,
    );
    cubit.loadCompanies();
    cubit.loadOperations();
  }

  Future<void> _createOrderHeader(OrderHeaderState state) async {
    if (getIt<MenuCubit>().user?.profile?.isB2B ?? false) {
      if (state is! OrderHeaderLoading) {
        final cubitOrderHeader = getIt<OrderHeaderCubit>();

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
    if (!context.mounted) {
      return;
    } else {
      // ignore: use_build_context_synchronously
      if (Helpers.getCurrentUrlPath(context) ==
          AppRoutes.completedOrders.webPath) {
        // ignore: use_build_context_synchronously
        GoRouter.of(context).pushRoute(AppRoutes.orders);
      }
    }

    cubit.resetPageAndOrders();
    cubit.loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OrdersCubit, OrdersState>(
      listener: (context, state) {
        if (state is OrdersError) {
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
        log('${state.runtimeType}', name: 'OrdersPage');
        return BaseLinearLoadingIndicatorWrapper(
          isLoading: state is OrdersLoading &&
              MaterialTheme.getScreenSize(context) != ScreenSize.compact,
          child: ScrollbarTheme(
            data: const ScrollbarThemeData(
              crossAxisMargin: -22,
            ),
            // Topo vem do shell (root_page + so_route_chrome): sem AppBar.
            child: Scaffold(
              backgroundColor: SoColor.background,
              body: state is OrdersError
                  ? BaseErrorRefreshDisplay(
                      message: 'Erro ao carregar pedidos',
                      onConfirm: () async {
                        cubit.resetPageAndOrders();
                        await cubit.loadOrders();
                      },
                    )
                  : Padding(
                      padding: const EdgeInsets.only(
                        left: 22,
                        right: 22,
                      ),
                      child: RefreshIndicator(
                        triggerMode: RefreshIndicatorTriggerMode.onEdge,
                        onRefresh: () async {
                          cubit.resetPageAndOrders();
                          await cubit.loadOrders();
                        },
                        child: SingleChildScrollView(
                          clipBehavior: Clip.none,
                          physics: const ClampingScrollPhysics(),
                          controller: cubit.scrollController,
                          child: Stack(
                            children: [
                              if (MaterialTheme.getScreenSize(context) !=
                                      ScreenSize.compact &&
                                  widget.type?.value == 'pending') ...[
                                Positioned(
                                  top: 40,
                                  right: 0,
                                  child: BlocBuilder<OrderHeaderCubit,
                                      OrderHeaderState>(
                                    builder: (context, state) {
                                      return SizedBox(
                                        width: 200,
                                        child: SoButton(
                                          label: 'Novo Pedido',
                                          icon: Icons.add_rounded,
                                          loading: state is OrderHeaderLoading,
                                          onPressed: () async {
                                            await _createOrderHeader(state);
                                          },
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  const Gap(22),
                                  SoSectionLabel(
                                    widget.type?.value == 'pending'
                                        ? (getIt<MenuCubit>()
                                                    .user
                                                    ?.profile
                                                    ?.isB2B) ??
                                                false
                                            ? 'Pedidos em Andamento'
                                            : 'Histórico de Pedidos'
                                        : 'Pedidos Concluídos',
                                  ),
                                  const Gap(8),
                                  SizedBox(
                                    width:
                                        MaterialTheme.getScreenSize(context) ==
                                                ScreenSize.compact
                                            ? double.infinity
                                            : MediaQuery.sizeOf(context).width *
                                                0.35,
                                    child: Column(
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: SizedBox(
                                                height: 44,
                                                child: SearchBar(
                                                  controller:
                                                      cubit.searchController,
                                                  hintText: 'Buscar',
                                                  hintStyle:
                                                      WidgetStateProperty.all(
                                                    const TextStyle(
                                                      fontFamily: soFontFamily,
                                                      fontSize: 14,
                                                      color:
                                                          SoColor.neutral400,
                                                    ),
                                                  ),
                                                  textStyle:
                                                      WidgetStateProperty.all(
                                                    const TextStyle(
                                                      fontFamily: soFontFamily,
                                                      fontSize: 14,
                                                      color: SoColor.ink,
                                                    ),
                                                  ),
                                                  autoFocus: false,
                                                  onSubmitted: (value) async {
                                                    cubit.resetPageAndOrders();
                                                    await cubit.loadOrders();
                                                  },
                                                  leading: const Icon(
                                                    Icons.search,
                                                    color: SoColor.muted,
                                                  ),
                                                  trailing: [
                                                    AnimatedOpacity(
                                                      opacity: cubit
                                                              .searchController
                                                              .text
                                                              .isNotEmpty
                                                          ? 1
                                                          : 0,
                                                      duration: const Duration(
                                                        milliseconds: 300,
                                                      ),
                                                      child: IconButton(
                                                        onPressed: () {
                                                          cubit
                                                              .resetPageAndOrders();
                                                          cubit.searchController
                                                              .clear();
                                                          cubit.loadOrders();
                                                        },
                                                        icon: const Icon(
                                                          Icons.clear,
                                                          color: SoColor.muted,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                  elevation:
                                                      WidgetStateProperty.all(
                                                          0),
                                                  backgroundColor:
                                                      WidgetStateProperty.all(
                                                    SoColor.card,
                                                  ),
                                                  side: WidgetStateProperty.all(
                                                    const BorderSide(
                                                      color: SoColor.border,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            // const Gap(16),
                                            // IntrinsicWidth(
                                            //   child: OrderSuffixFilter(context),
                                            // ),
                                          ],
                                        ),
                                        const Gap(16),
                                        SizedBox(
                                          width: double.maxFinite,
                                          child: Wrap(
                                            alignment:
                                                WrapAlignment.spaceBetween,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.end,
                                            runSpacing: 8,
                                            children: [
                                              if (state
                                                  is OrdersLoaded) // Verifica se o estado é OrdersLoaded
                                                Text(
                                                    '${state.orders.length}${(state.orders.length >= 50 ? '+' : '')}${(state.orders.length == 1 ? ' resultado' : ' resultados')}',
                                                    style: const TextStyle(
                                                      fontFamily: soFontFamily,
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: SoColor.muted,
                                                    ))
                                              else
                                                const SizedBox(),
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  if (!MaterialTheme
                                                      .isCompactScreen(
                                                          context)) ...[
                                                    SoPill(
                                                      label: 'Recarregar',
                                                      onTap:
                                                          state is OrdersLoading
                                                              ? null
                                                              : () {
                                                                  cubit
                                                                      .resetPageAndOrders();
                                                                  cubit
                                                                      .loadOrders();
                                                                },
                                                    ),
                                                    const Gap(8),
                                                  ],
                                                  SoPill(
                                                    // O contador do BaseChip
                                                    // vai no rótulo: SoPill não
                                                    // tem badge.
                                                    label: cubit.filters
                                                                .selectedFiltersCount >
                                                            0
                                                        ? 'Filtros (${cubit.filters.selectedFiltersCount})'
                                                        : 'Filtros',
                                                    active: cubit.filters
                                                            .selectedFiltersCount >
                                                        0,
                                                    onTap: () {
                                                      OrdersListingFilterModal
                                                          .show(context,
                                                              widget.type);
                                                    },
                                                  ),
                                                  const Gap(8),
                                                  BaseOverlay(
                                                    dropdownWidth: 200,
                                                    overlayChild: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children:
                                                          SortOption.values
                                                              .map(
                                                                  (option) =>
                                                                      ListTile(
                                                                        leading:
                                                                            Icon(
                                                                          option
                                                                              .icon,
                                                                          color: option.value == cubit.selectedSortOption
                                                                              ? Theme.of(context).colorScheme.primary
                                                                              : Theme.of(context).colorScheme.onSurface,
                                                                        ),
                                                                        title:
                                                                            Text(
                                                                          option
                                                                              .label,
                                                                          style: Theme.of(context)
                                                                              .textTheme
                                                                              .bodyMedium
                                                                              ?.copyWith(
                                                                                fontWeight: FontWeight.w500,
                                                                                color: option.value == cubit.selectedSortOption ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurface,
                                                                              ),
                                                                        ),
                                                                        onTap:
                                                                            () {
                                                                          cubit.setSelectedSortOption(
                                                                              option.value);
                                                                          cubit.toggleSortOrder(
                                                                              option.sortType,
                                                                              option.sortField);
                                                                        },
                                                                      ))
                                                              .toList(),
                                                    ),
                                                    child: SoPill(
                                                      onTap: () {
                                                        if (MaterialTheme
                                                                .getScreenSize(
                                                                    context) !=
                                                            ScreenSize
                                                                .compact) {
                                                          return;
                                                        }
                                                        SortOptionsModal.show(
                                                            context);
                                                      },
                                                      label: 'Ordenar',
                                                    ),
                                                  ),
                                                ],
                                              )
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // BaseButton(
                                  //   onPressed: () async {
                                  //     await cubit.loadOrders(
                                  //       sellerId: '301',
                                  //       startDate: DateTime.now().subtract(
                                  //         const Duration(days: 7),
                                  //       ),
                                  //       endDate: DateTime.now(),
                                  //       sortType: SortType.desc,
                                  //     );
                                  //   },
                                  //   child: state is OrdersLoading
                                  //       ? const BaseCircularLoadingIndicator()
                                  //       : const Text('Buscar pedidos'),
                                  // ),
                                  if (state is OrdersLoading &&
                                      state.showLoading) ...[
                                    const Gap(16),
                                    OrderListingCardShimmer(
                                      itemCount: MaterialTheme.getScreenSize(
                                                  context) ==
                                              ScreenSize.compact
                                          ? 6
                                          : 18,
                                    ),
                                  ],
                                  if (state is OrdersLoading &&
                                      state.oldOrders.isNotEmpty) ...[
                                    const Gap(16),
                                    OrdersList(
                                      orders: state.oldOrders,
                                      itemCount: state.oldOrders.length +
                                          (MaterialTheme.getScreenSize(
                                                      context) ==
                                                  ScreenSize.compact
                                              ? 3
                                              : 6),
                                    ),
                                  ],
                                  if (state is OrdersLoaded) ...[
                                    const Gap(16),
                                    OrdersList(
                                      orders: state.orders,
                                      itemCount: state.orders.length,
                                    ),
                                  ],
                                  if (cubit.orders.isNotEmpty &&
                                      cubit.hasReachedMax) ...[
                                    const Gap(16),
                                    const Align(
                                      alignment: Alignment.center,
                                      child: Text(
                                        'Você chegou ao fim!',
                                        style: TextStyle(
                                          fontFamily: soFontFamily,
                                          fontSize: 12,
                                          color: SoColor.muted,
                                        ),
                                      ),
                                    ),
                                    Gap(
                                      MediaQuery.sizeOf(context).height * 0.2,
                                    ),
                                  ],
                                  if (state is OrdersLoaded &&
                                      state.orders.isEmpty) ...[
                                    const Gap(16),
                                    SizedBox(
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.5,
                                      width: double.infinity,
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const SearchResultListNotFound(
                                            message: 'Nenhum pedido encontrado',
                                          ),
                                          const Gap(16),
                                          BlocBuilder<OrderHeaderCubit,
                                                  OrderHeaderState>(
                                              builder: (context, state) {
                                            return IntrinsicWidth(
                                              child: SoButton(
                                                label: 'Criar novo pedido',
                                                loading:
                                                    state is OrderHeaderLoading,
                                                onPressed: () async {
                                                  await _createOrderHeader(state);
                                                },
                                              ),
                                            );
                                          }),
                                        ],
                                      ),
                                    ),
                                  ],
                                  const Gap(22),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
              floatingActionButton: cubit.orders.isNotEmpty
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        ReturnToTopButton(
                            scrollController: cubit.scrollController),
                        if (MaterialTheme.isCompactScreen(context))
                          BlocBuilder<OrderHeaderCubit, OrderHeaderState>(
                            builder: (context, state) {
                              return FloatingActionButton.extended(
                                heroTag: 'new_order',
                                backgroundColor: SoColor.primary,
                                foregroundColor: SoColor.onPrimary,
                                shape: const StadiumBorder(),
                                onPressed: () async {
                                  await _createOrderHeader(state);
                                },
                                label: state is OrderHeaderLoading
                                    ? const SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: BaseCircularLoadingIndicator(
                                          color: Colors.white,
                                          strokeWidth: 3.0,
                                        ),
                                      )
                                    : const Text(
                                        'Novo Pedido',
                                        style: TextStyle(
                                          fontFamily: soFontFamily,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: SoColor.onPrimary,
                                        ),
                                      ),
                              );
                            },
                          ),
                      ],
                    )
                  : null,
            ),
          ),
        );
      },
    );
  }
}
