// Flutter imports:
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_debit_info_widget.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/header/order_customer_graphic_indicators.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/header/order_customer_table_indicator.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_dropdown_button_form_field.dart';
import 'package:jslabs_theme/widgets/primitives/base_error_refresh_display.dart';
import 'package:jslabs_theme/widgets/primitives/base_form_field.dart';
import 'package:jslabs_theme/widgets/primitives/base_form_field_shimmer.dart';
import 'package:jslabs_theme/widgets/primitives/base_overlay.dart';
import 'package:jslabs_theme/widgets/responsive/responsive_flexible.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/company/presentation/widgets/company_selector.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_search.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/entities/operation.dart';
import 'package:app_jspecas/modules/order/modules/output_type/domain/entities/output_type.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/header/order_wallet_negotiation_list.dart';

class OrderWalletStageHeader extends StatelessWidget {
  const OrderWalletStageHeader({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderWalletCubit>();

    return Padding(
      padding: const EdgeInsets.only(bottom: 100),
      child: Column(
        children: [
          BlocBuilder<OrderWalletCubit, OrderWalletState>(
            builder: (context, state) {
              if (state is OrderWalletError) {
                return BaseErrorRefreshDisplay(
                  message: 'Erro ao carregar as informações do pedido',
                  onConfirm: () async {
                    await cubit.loadOrderInfo();
                  },
                );
              }

              // if (state is OrderWalletLoading || !cubit.hasOrderInfoLoaded) {
              //   return const Center(
              //     child: OrderWalletUserShimmer(),
              //   );
              // }

              return Form(
                key: cubit.userFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if ((state is! OrderWalletLoading) &&
                        MaterialTheme.isCompactScreen(context))
                      const CustomerDebitInfoWidget(),
                    SizedBox(
                      width: double.infinity,
                      child: Text(
                        Helpers.isOrder(cubit.order?.orderHeader.operation?.id)
                            ? 'Dados do Pedido'
                            : 'Dados do Orçamento',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    const Gap(16),
                    Flex(
                      direction: MaterialTheme.getScreenSize(context) ==
                              ScreenSize.compact
                          ? Axis.vertical
                          : Axis.horizontal,
                      children: [
                        ResponsiveFlexible(
                          child: BaseOverlay(
                            showOverlay: !(cubit.user?.profile?.isB2B ?? false),
                            overlayChild: CustomerSearch(
                              onCustomerSelected: (customer) async {
                                await cubit.setCustomer();
                              },
                            ),
                            child: BaseFormField(
                              labelText: 'Parceiro',
                              hintText: 'Selecione o parceiro',
                              enabled: !(cubit.user?.profile?.isB2B ?? false),
                              readOnly: cubit.user?.profile?.isB2B ?? false,
                              validator: (value) {
                                if (cubit.order?.orderHeader.customer == null) {
                                  return 'Informe o CPF ou CNPJ';
                                }
                                return null;
                              },
                              prefixIcon: cubit.hasDebitFinance != null &&
                                      cubit.hasDebitFinance!.hasDebitFinance
                                  ? Icons.warning
                                  : null,
                              initialValue: cubit
                                          .order?.orderHeader.customer?.name !=
                                      null
                                  ? '${cubit.order?.orderHeader.customer?.id} - ${cubit.order?.orderHeader.customer?.name}'
                                  : null,
                              subTitle:
                                  cubit.order?.orderHeader.customer?.document !=
                                          null
                                      ? Helpers.maskDocument(cubit.order!
                                          .orderHeader.customer!.document!)
                                      : null,
                              suffixIcon: !(cubit.user?.profile?.isB2B ?? false)
                                  ? Icons.edit
                                  : null,
                              onTap: () async {
                                if (MaterialTheme.getScreenSize(context) !=
                                    ScreenSize.compact) {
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
                                  (value) async {
                                    await cubit.setCustomer();
                                  },
                                );
                              },
                            ),
                          ),
                        ),
                        const Gap(16),
                        ResponsiveFlexible(
                          child: BaseOverlay(
                            overlayChild: CompanySelector(
                              onCompanySelected: (company) {
                                cubit.setStockCompany(
                                  stockCompany: company,
                                  updateSelector: true,
                                );
                              },
                            ),
                            child: BaseFormField(
                              labelText: 'Empresa de Estoque',
                              hintText: 'Selecione a empresa de estoque',
                              validator: (value) {
                                if (cubit.order?.orderHeader.stockCompany ==
                                    null) {
                                  return 'Informe a empresa de estoque';
                                }
                                return null;
                              },
                              initialValue: cubit
                                  .order?.orderHeader.stockCompany?.fantasyName,
                              subTitle: cubit.order?.orderHeader.stockCompany
                                          ?.document !=
                                      null
                                  ? Helpers.maskDocument(cubit.order!
                                      .orderHeader.stockCompany!.document)
                                  : null,
                              suffixIcon: Icons.edit,
                              onTap: () async {
                                if (MaterialTheme.getScreenSize(context) !=
                                    ScreenSize.compact) {
                                  return;
                                }
                                await CompanySelector.show(
                                  context: context,
                                  title: 'Escolha a Empresa de Estoque',
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                    if ((state is! OrderWalletLoading) &&
                        MaterialTheme.getScreenSize(context) ==
                            ScreenSize.compact &&
                        cubit.customerIndicator != null)
                      Column(
                        children: [
                          const Gap(15),
                          OrderCustomerTableIndicator(
                            customerIndicator: cubit.customerIndicator!,
                          ),
                        ],
                      ),
                    if ((state is! OrderWalletLoading) &&
                        MaterialTheme.getScreenSize(context) ==
                            ScreenSize.compact &&
                        cubit.customerGraphIndicators != null &&
                        cubit.customerGraphIndicators!.hasValidGraph)
                      Column(
                        children: [
                          const Gap(15),
                          OrderCustomerGraphicIndicators(
                            customerGraphIndicatorModel:
                                cubit.customerGraphIndicators!,
                          ),
                        ],
                      ),
                    if (MaterialTheme.getScreenSize(context) ==
                        ScreenSize.compact) ...[
                      const Gap(16),
                      const OrderWalletNegotiationList()
                    ],
                    const Gap(16),
                    Flex(
                      direction: MaterialTheme.getScreenSize(context) ==
                              ScreenSize.compact
                          ? Axis.vertical
                          : Axis.horizontal,
                      children: [
                        cubit.outputTypes.isNotEmpty
                            ? ResponsiveFlexible(
                                child: BaseDropdownButtonFormField<OutputType>(
                                  labelText: 'Tipo de Saída',
                                  hintText: 'Selecione o tipo de saída',
                                  enabled: true,
                                  filled: true,
                                  validator: (value) {
                                    if (cubit.order!.orderHeader.outputType ==
                                        null) {
                                      return 'Informe o tipo de saída';
                                    }
                                    return null;
                                  },
                                  value: cubit.order?.orderHeader.outputType,
                                  items: cubit.outputTypes.map(
                                    (e) {
                                      return DropdownMenuItem(
                                        value: e,
                                        child: Text(e.name!),
                                      );
                                    },
                                  ).toList(),
                                  onChanged: (value) async {
                                    await cubit.setOutputType(
                                        outputType: value!);
                                  },
                                ),
                              )
                            : state is OrderWalletLoading
                                ? const ResponsiveFlexible(
                                    child: BaseFormFieldShimmer())
                                : ResponsiveFlexible(
                                    child: Row(
                                      children: [
                                        Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            SelectableText(
                                              'Tipo de Saída',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurface,
                                                    fontSize: 16,
                                                  ),
                                            ),
                                            const SizedBox(
                                              height: 8,
                                            ),
                                            Center(
                                              child: Helpers.refreshButton(
                                                context,
                                                () async =>
                                                    cubit.loadOrderInfo(),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                        const Gap(16),
                        cubit.operations.isNotEmpty
                            ? ResponsiveFlexible(
                                child: BaseDropdownButtonFormField<Operation>(
                                  labelText: 'TOP',
                                  hintText: 'Selecione a TOP',
                                  filled: !((cubit.order?.orderHeader.isOrder ??
                                          false) &&
                                      (cubit.order?.orderHeader.hasOrigin ??
                                          false)),
                                  enabled:
                                      !((cubit.order?.orderHeader.isOrder ??
                                              false) &&
                                          (cubit.order?.orderHeader.hasOrigin ??
                                              false)),
                                  onChanged: (operation) {
                                    cubit.setOperation(operation: operation!);
                                  },
                                  value: cubit.operations.firstWhereOrNull(
                                      (element) =>
                                          element.id ==
                                          cubit.order?.orderHeader.operation
                                              ?.id),
                                  items: cubit.operations.map((operation) {
                                    return DropdownMenuItem(
                                      value: operation,
                                      child: Text(
                                        '${operation.id} - ${operation.description}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              fontSize: 16,
                                            ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              )
                            : state is OrderWalletLoading
                                ? const ResponsiveFlexible(
                                    child: BaseFormFieldShimmer())
                                : ResponsiveFlexible(
                                    child: Row(
                                      children: [
                                        Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            SelectableText(
                                              'TOP',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurface,
                                                    fontSize: 16,
                                                  ),
                                            ),
                                            const SizedBox(
                                              height: 8,
                                            ),
                                            Center(
                                              child: Helpers.refreshButton(
                                                context,
                                                () async =>
                                                    cubit.loadOrderInfo(),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                      ],
                    ),
                    if ((state is! OrderWalletLoading) &&
                        MaterialTheme.getScreenSize(context) !=
                            ScreenSize.compact &&
                        cubit.customerIndicator != null)
                      Column(
                        children: [
                          const Gap(15),
                          OrderCustomerTableIndicator(
                            customerIndicator: cubit.customerIndicator!,
                          ),
                        ],
                      ),
                    if ((state is! OrderWalletLoading) &&
                        MaterialTheme.getScreenSize(context) !=
                            ScreenSize.compact &&
                        cubit.customerGraphIndicators != null &&
                        cubit.customerGraphIndicators!.hasValidGraph)
                      Column(
                        children: [
                          const Gap(15),
                          OrderCustomerGraphicIndicators(
                            customerGraphIndicatorModel:
                                cubit.customerGraphIndicators!,
                          ),
                        ],
                      ),
                    if (MaterialTheme.getScreenSize(context) !=
                        ScreenSize.compact) ...[
                      const Gap(16),
                      const OrderWalletNegotiationList(
                        height: 200,
                      )
                    ],
                    const Gap(16),
                    Flex(
                      direction: MaterialTheme.getScreenSize(context) ==
                              ScreenSize.compact
                          ? Axis.vertical
                          : Axis.horizontal,
                      children: [
                        ResponsiveFlexible(
                          child: BaseFormField(
                            labelText: 'Empresa de Negociação',
                            hintText: 'Selecione a empresa de negociação',
                            enabled: false,
                            readOnly: true,
                            initialValue:
                                cubit.order?.orderHeader.company?.fantasyName,
                            subTitle: cubit
                                        .order?.orderHeader.company?.document !=
                                    null
                                ? Helpers.maskDocument(
                                    cubit.order!.orderHeader.company!.document)
                                : null,
                          ),
                        ),
                        const Gap(16),
                        ResponsiveFlexible(
                          child: BaseDropdownButtonFormField(
                            labelText: 'Natureza',
                            hintText: 'Selecione a natureza',
                            enabled: false,
                            onChanged: (branch) {},
                            value: cubit.order?.orderHeader.origin?.id,
                            items: [
                              DropdownMenuItem(
                                value: cubit.order?.orderHeader.origin?.id,
                                child: Text(
                                  '${cubit.order?.orderHeader.origin?.id}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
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
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          // const SizedBox(
          //   height: 16,
          // ),
          // SizedBox(
          //   width: double.infinity,
          //   child: Text(
          //     'Dados do Cliente',
          //     style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          //       fontSize: 20,
          //     ),
          //   ),
          // ),
          // const SizedBox(
          //   height: 16,
          // ),
          // BaseTextFormField(
          //   labelText: 'CPF/CNPJ',
          //   decoration: BaseTextFormFieldDecorationType.filled,
          //   enabled: false,
          //   initialValue: cubit.order?.orderHeader.customer?.document != null
          //       ? Helpers.maskDocument(
          //           cubit.order!.orderHeader.customer!.document!)
          //       : 'Não informado',
          // ),
          // const SizedBox(
          //   height: 16,
          // ),
          // BaseTextFormField(
          //   labelText: 'Parceiro',
          //   decoration: BaseTextFormFieldDecorationType.filled,
          //   enabled: false,
          //   initialValue: cubit.order?.orderHeader.customer?.name,
          // ),
          // const SizedBox(
          //   height: 16,
          // ),
          // BaseTextFormField(
          //   labelText: 'CEP',
          //   decoration: BaseTextFormFieldDecorationType.filled,
          //   enabled: false,
          //   initialValue: cubit.order?.orderHeader.customer?.postalCode != null
          //       ? UtilBrasilFields.obterCep(
          //           cubit.order!.orderHeader.customer!.postalCode!)
          //       : 'Não informado',
          // ),
          // const SizedBox(
          //   height: 16,
          // ),
          // BaseTextFormField(
          //   labelText: 'Endereço',
          //   decoration: BaseTextFormFieldDecorationType.filled,
          //   enabled: false,
          //   initialValue:
          //       cubit.order?.orderHeader.customer?.addressComplement ??
          //           'Não informado',
          // ),
        ],
      ),
    );
  }
}
