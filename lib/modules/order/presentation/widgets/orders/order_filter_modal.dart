import 'dart:developer';

import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/customer/data/models/customer_model.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_search.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/pages/orders_page.dart';
import 'package:jslabs_theme/widgets/dialog/base_modal_dialog.dart';
import 'package:jslabs_theme/widgets/primitives/base_button.dart';
import 'package:jslabs_theme/widgets/primitives/base_dropdown_button_form_field.dart';
import 'package:jslabs_theme/widgets/primitives/base_form_field.dart';
import 'package:jslabs_theme/widgets/primitives/base_overlay.dart';
import 'package:jslabs_theme/widgets/primitives/base_overlay_v2.dart';
import 'package:jslabs_theme/widgets/responsive/responsive_builder.dart';
import 'package:jslabs_theme/widgets/responsive/responsive_expandable.dart';
import 'package:jslabs_theme/widgets/responsive/responsive_flexible.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/company/data/models/company_model.dart';
import 'package:app_jspecas/modules/company/presentation/widgets/company_selector.dart';
import 'package:app_jspecas/modules/order/data/models/order_filters_model.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_filters.dart';
import 'package:app_jspecas/modules/order/modules/operation/data/models/operation_model.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/entities/operation.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class OrdersListingFilterModal extends StatefulWidget {
  const OrdersListingFilterModal({super.key, this.type});

  final OrdersPageType? type;

  static Future<void> show(BuildContext context, OrdersPageType? type) {
    if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
      return showDialog(
        context: context,
        builder: (context) => OrdersListingFilterModal(
          type: type,
        ),
      );
    }
    return showModalBottomSheet(
        context: context,
        showDragHandle: true,
        useRootNavigator: true,
        isScrollControlled: true,
        builder: (context) => OrdersListingFilterModal(
              type: type,
            ));
  }

  @override
  State<OrdersListingFilterModal> createState() =>
      _OrdersListingFilterModalState();
}

class _OrdersListingFilterModalState extends State<OrdersListingFilterModal> {
  late final OverlayPortalController _companySelectorDropdownController;

  @override
  void initState() {
    _companySelectorDropdownController = OverlayPortalController();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, state) {
        log('Filter modal state: ${state.runtimeType}');
        return ResponsiveBuilder(
          mobileChild: BaseModalBottomSheet(
            icon: Icons.filter_list,
            title: 'Filtros',
            child: _form(context),
          ),
          desktopChild: BaseModalDialog(
            icon: Icons.filter_list,
            title: 'Filtros',
            maxWidth: MediaQuery.sizeOf(context).width * 0.5,
            child: _form(context),
          ),
        );
      },
    );
  }

  Widget _form(BuildContext context) {
    final cubit = context.read<OrdersCubit>();
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Gap(8),
        Flex(
            direction:
                MaterialTheme.getScreenSize(context) != ScreenSize.compact
                    ? Axis.horizontal
                    : Axis.vertical,
            children: [
              ResponsiveFlexible(
                flex: 2,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ResponsiveExpandable(
                      flex: MaterialTheme.getScreenSize(context) !=
                              ScreenSize.compact
                          ? 2
                          : 1,
                      // expands:
                      //     MaterialTheme.getScreenSize(context) == ScreenSize.compact,
                      child: BaseFormField(
                        labelText: 'Data',
                        hintText: 'Intervalo de datas',
                        textHeight: 2.6,
                        initialValue: cubit.filters.dateRange != null
                            ? '${Helpers.dateTimeToString(cubit.filters.dateRange!.start)} - ${Helpers.dateTimeToString(cubit.filters.dateRange!.end)}'
                            : null,
                        prefixIcon: Icons.calendar_today_rounded,
                        maxLines: cubit.filters.dateRange != null ? 2 : 1,
                        enabled: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Selecione o intervalo de datas';
                          }
                          return null;
                        },
                        onTap: () => Helpers.showDateRangePickerDialog(
                          context,
                          dateRange: cubit.filters.dateRange,
                          onConfirm: (dateRange) async {
                            cubit.updateFilters(
                              filters: OrderFiltersModel.fromEntity(
                                orderFilters: cubit.filters,
                              ).copyWith(
                                dateRange: dateRange,
                              ),
                            );
                          },
                        ),
                        readOnly: false,
                      ),
                    ),
                    if (!(getIt<MenuCubit>().user?.profile?.isB2B ??
                        false)) ...[
                      const Gap(16),
                      ResponsiveExpandable(
                        flex: MaterialTheme.getScreenSize(context) !=
                                ScreenSize.compact
                            ? 2
                            : 1,
                        // expands:
                        //     MaterialTheme.getScreenSize(context) == ScreenSize.compact,
                        child: BaseDropdownButtonFormField<OrderStatus>(
                          labelText: 'Status do Pedido',
                          hintText: 'Todos',
                          value: cubit.filters.status,
                          onChanged: (OrderStatus? newValue) {
                            cubit.updateFilters(
                              filters: OrderFiltersModel.fromEntity(
                                orderFilters: cubit.filters,
                              ).copyWith(
                                status: newValue,
                              ),
                            );
                          },
                          items: OrderStatus.values
                              .map<DropdownMenuItem<OrderStatus>>((value) {
                            return DropdownMenuItem<OrderStatus>(
                              value: value,
                              child: Text(value.name),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!(getIt<MenuCubit>().user?.profile?.isB2B ?? false)) ...[
                const Gap(16),
                ResponsiveFlexible(
                  child: BaseDropdownButtonFormField<Operation>(
                    labelText: 'TOP',
                    hintText: 'Todas',
                    overflow: TextOverflow.visible,
                    value: cubit.filters.operation,
                    onChanged: (Operation? newValue) {
                      cubit.updateFilters(
                        filters: OrderFiltersModel.fromEntity(
                          orderFilters: cubit.filters,
                        ).copyWith(
                          operation:
                              OperationModel.fromEntity(operation: newValue!),
                        ),
                      );
                    },
                    items: cubit.operations
                        .map<DropdownMenuItem<Operation>>((Operation value) {
                      return DropdownMenuItem<Operation>(
                        value: value,
                        child: Text("${value.id} - ${value.description}"),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ]),
        const Gap(16),
        if (!(getIt<MenuCubit>().user?.profile?.isB2B ?? false)) ...[
          BaseOverlayV2(
            overlayChildren: [
              SizedBox(
                width: 400,
                height: 400,
                child: CustomerSearch(
                  onCustomerSelected: (customer) {
                    cubit.updateFilters(
                      filters: OrderFiltersModel.fromEntity(
                              orderFilters: cubit.filters)
                          .copyWith(
                        customer: CustomerModel.fromEntity(customer: customer),
                      ),
                    );
                  },
                ),
              ),
            ],
            builder: (context, controller, child) {
              return BaseFormField(
                labelText: 'Parceiro',
                hintText: 'Selecione o Parceiro',
                textHeight: 2.6,
                initialValue: cubit.filters.customer?.name,
                suffixIcon: Icons.edit,
                onTap: () async {
                  if (context.mounted &&
                      MaterialTheme.getScreenSize(context) !=
                          ScreenSize.compact) {
                    if (controller.isOpen) {
                      controller.close();
                    } else {
                      controller.open();
                    }
                    return;
                  }
                  return await showModalBottomSheet(
                    context: context,
                    showDragHandle: true,
                    builder: (context) {
                      return CustomerSearch(
                        onCustomerSelected: (customer) {
                          cubit.updateFilters(
                            filters: OrderFiltersModel.fromEntity(
                                    orderFilters: cubit.filters)
                                .copyWith(
                              customer:
                                  CustomerModel.fromEntity(customer: customer),
                            ),
                          );
                          if (context.canPop()) {
                            context.pop();
                          }
                        },
                      );
                    },
                  );
                },
              );
            },
          ),
        ],
        const Gap(16),
        BaseOverlay(
          dropdownController: _companySelectorDropdownController,
          overlayChild: CompanySelector(
            title: 'Empresa de Estoque',
            changeStockCompany: false,
            onCompanySelected: (company) {
              cubit.updateFilters(
                filters:
                    OrderFiltersModel.fromEntity(orderFilters: cubit.filters)
                        .copyWith(
                  company: CompanyModel.fromEntity(company: company),
                ),
              );
              _companySelectorDropdownController.hide();
            },
          ),
          child: BaseFormField(
            labelText: 'Empresa de Estoque',
            hintText: 'Selecione a empresa de estoque',
            textHeight: 2.6,
            initialValue: cubit.filters.company?.fantasyName,
            suffixIcon: Icons.edit,
            onTap: () async {
              if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
                return;
              }

              await CompanySelector.show(
                  context: context,
                  title: 'Empresa de Estoque',
                  changeStockCompany: false,
                  onCompanySelected: (company) {
                    cubit.updateFilters(
                      filters: OrderFiltersModel.fromEntity(
                              orderFilters: cubit.filters)
                          .copyWith(
                        company: CompanyModel.fromEntity(company: company),
                      ),
                    );
                    context.pop();
                  });
            },
          ),
        ),
        const Gap(16),
        Row(
          children: [
            Expanded(
              child: BaseButton(
                filled: false,
                onPressed: () {
                  cubit.resetFilters();
                },
                child: Text(
                  'Limpar',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: BaseButton(
                onPressed: () {
                  cubit.resetPageAndOrders();
                  cubit.loadOrders();
                  Navigator.pop(context, true);
                },
                child: Text(
                  'OK',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
