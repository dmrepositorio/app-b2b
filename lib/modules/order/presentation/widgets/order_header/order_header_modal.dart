// Flutter imports:

// Flutter imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_cubit.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flash/flash_helper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

// Project imports:

import 'package:jslabs_theme/widgets/dialog/base_modal_dialog.dart';
import 'package:jslabs_theme/widgets/primitives/base_button.dart';
import 'package:jslabs_theme/widgets/primitives/base_dropdown_button_form_field.dart';
import 'package:jslabs_theme/widgets/primitives/base_form_field.dart';
import 'package:jslabs_theme/widgets/primitives/base_overlay.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:jslabs_theme/widgets/responsive/responsive_flexible.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/company/presentation/widgets/company_selector.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_search.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/entities/operation.dart';
import 'package:app_jspecas/modules/order/modules/output_type/domain/entities/output_type.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_header/order_header_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_header/order_header_state.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_header/order_header_modal_shimmer.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_header/order_header_negotiation_search.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class OrderHeaderModal extends StatefulWidget {
  const OrderHeaderModal({super.key});

  @override
  State<OrderHeaderModal> createState() => _OrderHeaderModalState();

  static Future<void> show(BuildContext context) async {
    final cubit = context.read<OrderHeaderCubit>();
    if (cubit.company != null &&
            (cubit.company?.pricingTableId == null ||
                cubit.company?.pricingTableId == 0) ||
        (cubit.company?.id == 1)) {
      context.showFlash<bool>(
        duration: const Duration(seconds: 10),
        builder: (context, controller) {
          return CustomBar(
            title: 'Erro',
            message:
                'Empresa ${cubit.company?.fantasyName} não possui tabela de preços',
            icon: Icons.warning_amber_rounded,
            controller: controller,
          );
        },
      );
      return;
    }

    if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
      await showDialog(
        context: context,
        builder: (context) {
          return const OrderHeaderModal();
        },
      );
      return;
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useRootNavigator: true,
      builder: (context) {
        return const OrderHeaderModal();
      },
    );
  }
}

class _OrderHeaderModalState extends State<OrderHeaderModal> {
  late final OrderHeaderCubit cubit;
  late final GoRouter router;

  late final OverlayPortalController _dropdownController;
  @override
  void initState() {
    super.initState();
    cubit = context.read<OrderHeaderCubit>();
    router = GoRouter.of(context);

    _dropdownController = OverlayPortalController();

    cubit.loadHeaderInfo();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OrderHeaderCubit, OrderHeaderState>(
      listener: (context, state) {
        if (state is OrderHeaderError) {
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
      },
      builder: (context, state) {
        if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
          return BaseModalDialog(
            title: Helpers.isOrder(cubit.orderHeader?.operation?.id)
                ? 'Cabeçalho do Pedido'
                : 'Cabeçalho do Orçamento',
            icon: Icons.receipt_long,
            closeButton: true,
            child: _mainForm(context, cubit, state),
          );
        }

        return BaseModalBottomSheet(
          icon: Icons.receipt_long,
          title: Helpers.isOrder(cubit.orderHeader?.operation?.id)
              ? 'Cabeçalho do Pedido'
              : 'Cabeçalho do Orçamento',
          child: /*  (state is OrderHeaderLoading && state.showLoading)
              ? const OrderHeaderModalShimmer()
              :  */
              _mainForm(context, cubit, state),
        );
      },
    );
  }

  List<Widget> _remainingFields(BuildContext context) {
    return [
      Flex(
        crossAxisAlignment: CrossAxisAlignment.start,
        direction: MaterialTheme.getScreenSize(context) == ScreenSize.compact
            ? Axis.vertical
            : Axis.horizontal,
        children: [
          // const Gap(16),
          ResponsiveFlexible(
            child: BaseOverlay(
              dropdownWidth: 400,
              overlayPosition: OverlayPosition.right,
              overlayChild: OrderHeaderNegotiationSearch(
                onNegotiationSelected: (negotiation) {
                  cubit.setNegotiation(negotiation: negotiation);
                },
              ),
              child: BaseFormField(
                labelText: (cubit.showMoreFields ||
                        MaterialTheme.getScreenSize(context) !=
                            ScreenSize.compact)
                    ? 'Tipo Negociação'
                    : null,
                hintText: 'Selecione o tipo de negociação',
                validator: (value) {
                  if (cubit.orderHeader?.negotiation == null) {
                    return 'Informe o tipo de negociação';
                  }
                  return null;
                },
                initialValue: cubit.orderHeader?.negotiation != null
                    ? '${cubit.orderHeader?.negotiation?.negotiationId} - ${cubit.orderHeader?.negotiation?.description}'
                    : null,
                suffixIcon: Icons.edit,
                onTap: () async {
                  if (MaterialTheme.getScreenSize(context) !=
                      ScreenSize.compact) {
                    return;
                  }
                  await OrderHeaderNegotiationSearch.show(context);
                },
              ),
            ),
          ),
          const Gap(16),
          ResponsiveFlexible(
            child: BaseDropdownButtonFormField(
              labelText: (cubit.showMoreFields ||
                      MaterialTheme.getScreenSize(context) !=
                          ScreenSize.compact)
                  ? 'Empresa de Negociação'
                  : null,
              enabled: false,
              onChanged: (branch) {},
              value: cubit.user?.company?.fantasyName,
              items: [
                DropdownMenuItem(
                  value: cubit.user?.company?.fantasyName,
                  child: Text(
                    '${cubit.user?.company?.id} - ${cubit.user?.company?.fantasyName}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.5),
                          fontSize: 16,
                        ),
                  ),
                ),
              ],
            ),
          ),
          const Gap(16),
          ResponsiveFlexible(
            child: BaseDropdownButtonFormField(
              labelText: (cubit.showMoreFields ||
                      MaterialTheme.getScreenSize(context) !=
                          ScreenSize.compact)
                  ? 'Centro de Resultado'
                  : null,
              enabled: false,
              onChanged: (branch) {},
              value: cubit.user?.resultCenter?.description,
              items: [
                DropdownMenuItem(
                  value: cubit.user?.resultCenter?.description,
                  child: Text(
                    '${cubit.user?.resultCenter?.id} - ${cubit.user?.resultCenter?.description}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.5),
                          fontSize: 16,
                        ),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    ];
  }

  Widget _mainForm(
      BuildContext context, OrderHeaderCubit cubit, OrderHeaderState state) {
    return Form(
      key: cubit.formKey,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              if ((state is OrderHeaderLoading && state.showLoading))
                const OrderHeaderModalShimmer()
              else ...[
                Flex(
                  direction:
                      MaterialTheme.getScreenSize(context) == ScreenSize.compact
                          ? Axis.vertical
                          : Axis.horizontal,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ResponsiveFlexible(
                      child: BaseOverlay(
                        showOverlay: !(cubit.user?.profile?.isB2B ?? false),
                        overlayChild: CustomerSearch(
                          onCustomerSelected: (customer) {
                            cubit.setCustomer(customer: customer);
                          },
                        ),
                        child: BlocBuilder<OrderHeaderCubit, OrderHeaderState>(
                            builder: (context, state) {
                          return BaseFormField(
                            labelText: 'Parceiro',
                            hintText: 'Selecione o parceiro',
                            enabled: !(cubit.user?.profile?.isB2B ?? false),
                            readOnly: cubit.user?.profile?.isB2B ?? false,
                            validator: (value) {
                              if (cubit.orderHeader?.customer == null) {
                                return 'Informe o CPF ou CNPJ';
                              }
                              return null;
                            },
                            prefixIcon: cubit.hasDebitFinance != null &&
                                    cubit.hasDebitFinance!.hasDebitFinance
                                ? Icons.warning
                                : null,
                            initialValue: cubit.orderHeader?.customer?.name,
                            subTitle:
                                cubit.orderHeader?.customer?.document != null
                                    ? Helpers.maskDocument(
                                        cubit.orderHeader!.customer!.document!)
                                    : null,
                            suffixIcon: !(cubit.user?.profile?.isB2B ?? false)
                                ? Icons.edit
                                : null,
                            onTap: () async {
                              if (MaterialTheme.getScreenSize(context) !=
                                  ScreenSize.compact) {
                                _dropdownController.show();
                                return;
                              }
                              await showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                showDragHandle: true,
                                builder: (context) {
                                  return const CustomerSearch();
                                },
                              ).then(
                                (value) => cubit.setCustomer(),
                              );
                            },
                          );
                        }),
                      ),
                    ),
                    const Gap(16),
                    ResponsiveFlexible(
                      child: BaseOverlay(
                        overlayChild: CompanySelector(
                          title: 'Empresa de Estoque',
                          onCompanySelected: (company) {
                            cubit.setStockCompany(stockCompany: company);
                          },
                        ),
                        child: BaseFormField(
                          labelText: 'Empresa de Estoque',
                          hintText: 'Selecione a empresa de estoque',
                          validator: (value) {
                            if (cubit.orderHeader?.stockCompany == null) {
                              return 'Informe a empresa de estoque do pedido';
                            }
                            return null;
                          },
                          initialValue:
                              cubit.orderHeader?.stockCompany?.fantasyName,
                          subTitle:
                              cubit.orderHeader?.stockCompany?.document != null
                                  ? Helpers.maskDocument(
                                      cubit.orderHeader!.stockCompany!.document)
                                  : null,
                          suffixIcon: Icons.edit,
                          onTap: () async {
                            // cubit.formKey.currentState!.validate();

                            if (MaterialTheme.getScreenSize(context) !=
                                ScreenSize.compact) {
                              _dropdownController.show();
                              return;
                            }

                            await CompanySelector.show(
                                context: context,
                                title: 'Empresa de Estoque',
                                onCompanySelected: (company) {
                                  cubit.setStockCompany(
                                    stockCompany: company,
                                  );
                                  context.pop();
                                });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                const Gap(16),
                Flex(
                  direction:
                      MaterialTheme.getScreenSize(context) == ScreenSize.compact
                          ? Axis.vertical
                          : Axis.horizontal,
                  children: [
                    ResponsiveFlexible(
                      child: BaseDropdownButtonFormField<Operation>(
                        labelText: 'TOP',
                        hintText: 'Selecione a TOP',
                        validator: (value) {
                          if (cubit.orderHeader?.operation == null) {
                            return 'Informe a TOP';
                          }
                          return null;
                        },
                        value: cubit.orderHeader?.operation,
                        items: cubit.operations.map(
                          (e) {
                            return DropdownMenuItem(
                              value: e,
                              child: Text('${e.id} - ${e.description}'),
                            );
                          },
                        ).toList(),
                        enabled:
                            (getIt<MenuCubit>().user?.profile?.isB2B ?? false)
                                ? false
                                : true,
                        onChanged: (value) async {
                          cubit.setOperation(operation: value);
                        },
                      ),
                    ),
                    const Gap(16),
                    ResponsiveFlexible(
                      child: BaseDropdownButtonFormField<OutputType>(
                        labelText: 'Tipo de Saída',
                        hintText: 'Selecione o tipo de saída',
                        validator: (value) {
                          if (cubit.orderHeader?.outputType == null) {
                            return 'Informe o tipo de saída';
                          }
                          return null;
                        },
                        value: cubit.orderHeader?.outputType,
                        items: cubit.outputTypes.map(
                          (e) {
                            return DropdownMenuItem(
                              value: e,
                              child: Text(e.name!),
                            );
                          },
                        ).toList(),
                        onChanged: (value) async {
                          cubit.setOutputType(outputType: value);
                        },
                      ),
                    ),
                  ],
                ),
                const Gap(16),
                if (MaterialTheme.getScreenSize(context) == ScreenSize.compact)
                  Row(
                    children: [
                      const Expanded(
                        child: Divider(),
                      ),
                      const Gap(8),
                      TextButton(
                          onPressed: () {
                            cubit.toggleShowMoreFields();
                          },
                          child: Text(
                            cubit.showMoreFields
                                ? 'Mostrar menos'
                                : 'Mostrar mais',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                          )),
                      const Gap(8),
                      const Expanded(
                        child: Divider(),
                      ),
                    ],
                  ),
                if (MaterialTheme.getScreenSize(context) != ScreenSize.compact)
                  ..._remainingFields(context)
                else
                  AnimatedCrossFade(
                    duration: const Duration(milliseconds: 300),
                    crossFadeState: cubit.showMoreFields
                        ? CrossFadeState.showFirst
                        : CrossFadeState.showSecond,
                    layoutBuilder:
                        (topChild, topChildKey, bottomChild, bottomChildKey) {
                      return topChild;
                    },
                    firstChild: Column(
                      children: _remainingFields(context),
                    ),
                    secondChild: const SizedBox.shrink(),
                  ),
              ],
              const Gap(16),
              Align(
                alignment:
                    MaterialTheme.getScreenSize(context) == ScreenSize.compact
                        ? Alignment.center
                        : Alignment.centerRight,
                child: BaseButton(
                  expands: MaterialTheme.getScreenSize(context) ==
                      ScreenSize.compact,
                  onPressed: () async {
                    if (cubit.formKey.currentState!.validate()) {
                      await cubit.createOrderHeader(
                        onOrderHeaderCreated: () {
                          getIt<OrdersCubit>().resetPageAndOrders();
                          router.pop();
                        },
                      );
                    }
                  },
                  child: state is OrderHeaderLoading && state.showLoading
                      ? CircularProgressIndicator(
                          color: Theme.of(context).colorScheme.onPrimary,
                        )
                      : AutoSizeText(
                          Helpers.isOrder(cubit.orderHeader?.operation?.id)
                              ? 'Criar Cabeçalho do Pedido'
                              : 'Criar Cabeçalho do Orçamento',
                          maxLines: 1,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
