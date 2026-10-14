// Flutter imports:

import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';

import 'package:jslabs_theme/widgets/primitives/base_button.dart';
import 'package:jslabs_theme/widgets/primitives/base_form_field.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_selector/customer_selector_cubit.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_selector/customer_selector_states.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_search.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_selector_shimmer.dart';
import 'package:app_jspecas/modules/home/presentation/bloc/home_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class CustomerSelector extends StatefulWidget {
  final bool showDragHandle;
  const CustomerSelector({
    super.key,
    this.showDragHandle = true,
  });

  @override
  State<CustomerSelector> createState() => _CustomerSelectorState();

  static Future<void> show(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (context) {
        return const CustomerSelector();
      },
    );
  }
}

class _CustomerSelectorState extends State<CustomerSelector> {
  late final CustomerSelectorCubit cubit;
  late final HomeCubit homeCubit;
  late final OrderWalletCubit orderWalletCubit;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    cubit = context.read<CustomerSelectorCubit>();
    cubit.retrieveCustomer();
    homeCubit = context.read<HomeCubit>();
    orderWalletCubit = context.read<OrderWalletCubit>();
  }

  @override
  Widget build(BuildContext context) {
    final router = getIt<GoRouter>();

    return BaseModalBottomSheet(
      icon: Icons.store_outlined,
      title: 'Selecionar o Parceiro',
      child: BlocBuilder<CustomerSelectorCubit, CustomerSelectorState>(
        builder: (context, state) {
          // final document = cubit.customer?.document ?? '';
          // final currentText =
          //     Helpers.sanitizeDocument(cubit.customerDocumentController.text);

          // if (document.isNotEmpty &&
          //     (currentText.isEmpty ||
          //         (currentText.isNotEmpty && currentText.length < 14))) {
          //   final maskedDocument = Helpers.maskDocument(document);
          //   cubit.customerDocumentController.text = maskedDocument;
          // }

          if (state is CustomerSelectorLoading &&
              cubit.shippingOptions.isEmpty) {
            return const Center(
              child: CustomerSelectorShimmer(),
            );
          }

          final walletCubit = getIt<OrderWalletCubit>();

          return Padding(
            padding: EdgeInsets.only(
              top: 10,
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Form(
              key: cubit.formKey,
              child: Column(
                children: [
                  BaseFormField(
                    hintText: 'Selecione o parceiro',
                    validator: (value) {
                      if (cubit.customer == null) {
                        return 'Informe o CPF ou CNPJ';
                      }
                      return null;
                    },
                    initialValue: cubit.customer?.name,
                    subTitle: cubit.customer?.document != null
                        ? Helpers.maskDocument(cubit.customer!.document!)
                        : null,
                    suffixIcon: Icons.edit,
                    prefixIcon: walletCubit.hasDebitFinance != null &&
                            walletCubit.hasDebitFinance!.hasDebitFinance
                        ? Icons.warning
                        : null,
                    onTap: () async {
                      // cubit.formKey.currentState!.validate();

                      final Customer? previousCustomer = cubit.customer;

                      await showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        showDragHandle: true,
                        builder: (context) {
                          return const CustomerSearch();
                        },
                      ).then((value) async {
                        if (cubit.isShowingModal ||
                            cubit.customer == previousCustomer) {
                          return;
                        }
                        await cubit.propagateChanges();
                      });
                    },
                  ),

                  const SizedBox(
                    height: 20,
                  ),
                  //TODO: Think about a better way to handle this, maybe buttonless form, each change triggers the save
                  BaseButton(
                    onPressed: () async {
                      if (state is CustomerSelectorLoading) {
                        return;
                      }

                      if (!cubit.formKey.currentState!.validate()) {
                        return;
                      }

                      // final searchCustomerResult = await cubit.searchCustomer(
                      //   customerDocument: Helpers.sanitizeDocument(
                      //     cubit.customerDocumentController.text,
                      //   ),
                      // );

                      // if (searchCustomerResult) {
                      // await cubit.saveShippingOption(
                      //   shippingOption: cubit.shippingOption!,
                      // );
                      await cubit.propagateChanges();
                      router.pop();
                      /*} else {
                        cubit.setShippingOption();
                      } */
                    },
                    borderRadius: 15,
                    child: state is CustomerSelectorLoading
                        ? CircularProgressIndicator(
                            color: Theme.of(context).colorScheme.onPrimary)
                        : Text(
                            'Salvar',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color:
                                      Theme.of(context).colorScheme.onPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
