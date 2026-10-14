// Dart imports:
import 'dart:developer';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

// Project imports:

import 'package:jslabs_theme/widgets/primitives/base_dropdown_button_form_field.dart';
import 'package:jslabs_theme/widgets/primitives/base_form_field.dart';
import 'package:app_jspecas/core/routes/so_route_chrome.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_search.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/entities/operation.dart';
import 'package:app_jspecas/modules/order/modules/output_type/domain/entities/output_type.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class OrderHeaderPage extends StatelessWidget {
  const OrderHeaderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderWalletCubit>();
    return BlocBuilder<OrderWalletCubit, OrderWalletState>(
      builder: (context, state) {
        if (state is OrderWalletLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final spec = soChromeFor(name: 'orderHeader');

        return Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: SoColor.background,
          appBar: SoHeader(
            title: spec.title,
            kind: spec.kind,
            showBack: Navigator.canPop(context),
            actions: [
              SoHeaderAction(
                id: 'save',
                icon: Icons.save,
                label: 'Salvar',
                onTap: () {
                  log('Save order');
                },
              ),
            ],
          ),
          body: Container(
            padding: const EdgeInsets.all(22),
            width: double.infinity,
            child: Form(
              child: SingleChildScrollView(
                child: SoCard(
                  child: Column(
                    children: [
                      const SizedBox(
                        width: double.infinity,
                        child: SoSectionLabel('Cabeçalho do pedido'),
                      ),
                      const Gap(16),
                      BaseFormField(
                        labelText: 'Parceiro',
                        hintText: 'Selecione o parceiro',
                        validator: (value) {
                          if (cubit.order?.orderHeader.customer == null) {
                            return 'Informe o CPF ou CNPJ';
                          }
                          return null;
                        },
                        initialValue: cubit.order?.orderHeader.customer?.name,
                        subTitle:
                            cubit.order?.orderHeader.customer?.document != null
                                ? Helpers.maskDocument(
                                    cubit.order!.orderHeader.customer!.document!)
                                : null,
                        prefixIcon: cubit.hasDebitFinance != null &&
                                cubit.hasDebitFinance!.hasDebitFinance
                            ? Icons.warning
                            : null,
                        suffixIcon: Icons.edit,
                        onTap: () async {
                          await showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            showDragHandle: true,
                            builder: (context) {
                              return const CustomerSearch();
                            },
                          ).then(
                            (value) async {
                              // await cubit.initOrder();
                            },
                          );
                        },
                      ),
                      // const Gap(16),
                      // BaseFormField(
                      //   labelText: 'Tipo Negociação',
                      //   hintText: 'Selecione o tipo de negociação',
                      //   validator: (value) {
                      //     if (cubit.order?.negotiation == null) {
                      //       return 'Informe o tipo de negociação';
                      //     }
                      //     return null;
                      //   },
                      //   initialValue: cubit.order?.negotiation?.description,
                      //   suffixIcon: Icons.edit,
                      //   onTap: () async {
                      //     await showModalBottomSheet(
                      //       context: context,
                      //       showDragHandle: true,
                      //       isScrollControlled: true,
                      //       builder: (context) {
                      //         return const Placeholder();
                      //       },
                      //     );
                      //   },
                      // ),
                      const Gap(16),
                      BaseFormField(
                        labelText: 'Empresa de Estoque',
                        hintText: 'Selecione a empresa de estoque',
                        validator: (value) {
                          if (cubit.order?.orderHeader.company == null) {
                            return 'Informe a empresa de estoque do pedido';
                          }
                          return null;
                        },
                        initialValue:
                            cubit.order?.orderHeader.stockCompany?.fantasyName,
                        subTitle: cubit
                                    .order?.orderHeader.stockCompany?.document !=
                                null
                            ? Helpers.maskDocument(
                                cubit.order!.orderHeader.stockCompany!.document)
                            : null,
                        suffixIcon: Icons.edit,
                        onTap: () async {
                          // cubit.formKey.currentState!.validate();

                          final Company? previousCompany =
                              cubit.order?.orderHeader.stockCompany;

                          await showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            showDragHandle: true,
                            builder: (context) {
                              return BaseModalBottomSheet(
                                icon: Icons.store_outlined,
                                title: 'Escolha a Empresa',
                                child: SizedBox(
                                  height: 300,
                                  child: ListView.builder(
                                    itemCount: cubit.companies.length,
                                    itemBuilder: (context, index) {
                                      final company = cubit.companies[index];

                                      return ListTile(
                                        title: Text(company.fantasyName),
                                        subtitle: Text(Helpers.maskDocument(
                                            company.document)),
                                        trailing: Icon(
                                          company.id ==
                                                  cubit.order?.orderHeader.company
                                                      ?.id
                                              ? Icons.check_circle_outline_rounded
                                              : Icons
                                                  .radio_button_unchecked_rounded,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        ),
                                        onTap: () async {
                                          // await cubit.setCompany(
                                          //     company: company,);
                                          // router.pop();
                                        },
                                      );
                                    },
                                  ),
                                ),
                              );
                            },
                          ).then((value) async {
                            if (cubit.order?.orderHeader.stockCompany ==
                                previousCompany) {
                              return;
                            }
                          });
                        },
                      ),
                      const Gap(16),
                      BaseDropdownButtonFormField<Operation>(
                        labelText: 'TOP',
                        hintText: 'Selecione a TOP',
                        validator: (value) {
                          return null;
                        },
                        value: cubit.operations.firstWhere(
                          (operation) => operation.id == 1000,
                        ),
                        items: cubit.operations.map((e) {
                          return DropdownMenuItem(
                            value: e,
                            child: Text('${e.id} - ${e.description}'),
                          );
                        }).toList(),
                        onChanged: (value) async {},
                      ),
                      const Gap(16),
                      BaseDropdownButtonFormField<OutputType>(
                        labelText: 'Tipo de Saída',
                        hintText: 'Selecione o tipo de saída',
                        validator: (value) {
                          return null;
                        },
                        value: cubit.outputTypes.firstWhere(
                          (outputType) => outputType.value == 'Entrega',
                        ),
                        items: cubit.outputTypes.map((e) {
                          return DropdownMenuItem(
                            value: e,
                            child: Text(e.name!),
                          );
                        }).toList(),
                        onChanged: (value) async {},
                      ),
                      // const Gap(16),
                      // BaseDropdownButtonFormField(
                      //   labelText: 'Empresa de Negociação',
                      //   enabled: false,
                      //   onChanged: (branch) {},
                      //   value: cubit.user?.company?.fantasyName,
                      //   items: [
                      //     DropdownMenuItem(
                      //       value: cubit.user?.company?.fantasyName,
                      //       child: Text(
                      //         '${cubit.user?.company?.id} - ${cubit.user?.company?.fantasyName}',
                      //         style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      //           fontSize: 16,
                      //         ),
                      //       ),
                      //     ),
                      //   ],
                      // ),
                      // const Gap(16),
                      // BaseDropdownButtonFormField(
                      //   labelText: 'Centro de Resultado',
                      //   enabled: false,
                      //   onChanged: (branch) {},
                      //   value: cubit.user?.resultCenter?.description,
                      //   items: [
                      //     DropdownMenuItem(
                      //       value: cubit.user?.resultCenter?.description,
                      //       child: Text(
                      //         '${cubit.user?.resultCenter?.id} - ${cubit.user?.resultCenter?.description}',
                      //         style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      //           fontSize: 16,
                      //         ),
                      //       ),
                      //     ),
                      //   ],
                      // ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
