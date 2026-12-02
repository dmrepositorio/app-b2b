// Flutter imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

// Project imports:

import 'package:jslabs_theme/widgets/primitives/base_text_form_field.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_selector/customer_selector_cubit.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_selector/customer_selector_states.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_selector_shimmer.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class CustomerSearch extends StatelessWidget {
  final Function(Customer customer)? onCustomerSelected;

  const CustomerSearch({
    super.key,
    this.onCustomerSelected,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CustomerSelectorCubit>();
    final router = GoRouter.of(context);
    return BaseModalBottomSheet(
      title: 'Buscar Parceiro',
      icon: MaterialTheme.getScreenSize(context) != ScreenSize.compact
          ? null
          : Icons.group_outlined,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BaseTextFormField(
            hintText: 'Nome/Razão Social, CPF/CNPJ ou cidade',
            prefixIcon: const Icon(
              Icons.search_rounded,
            ),
            controller: cubit.customerDocumentController,
            onChanged: (value) {
              cubit.onSearchChanged(value);
            },
            decoration: BaseTextFormFieldDecorationType.outlined,
            suffixWidget:
                (cubit.user != null && cubit.user?.profile?.value == 'P')
                    ? IconButton(
                        icon: Icon(
                          Icons.person_add_alt,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        onPressed: () async {
                          while (context.canPop()) {
                            context.pop();
                          }
                          context.pushNamed(AppRoutes.customerCreation.name);
                        },
                      )
                    : null,
          ),
          BlocBuilder<CustomerSelectorCubit, CustomerSelectorState>(
            builder: (context, state) {
              if (state is CustomerSelectorInitial) {
                return const SizedBox.shrink();
              }

              if (state is CustomerSelectorLoading) {
                return const Center(
                  child: CustomerSelectorShimmer(
                    itemCount: 4,
                  ),
                );
              }

              if (cubit.customers.isEmpty) {
                if (state is CustomerSelectorLoaded &&
                    cubit.customerDocumentController.text.trim().isNotEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'Nenhum cliente encontrado.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              }

              return SizedBox(
                height: 300,
                child: ListView.builder(
                  itemCount: cubit.customers.length,
                  shrinkWrap: true,
                  itemBuilder: (context, index) {
                    final customer = cubit.customers[index];

                    return ListTile(
                      leading: Icon(
                        (customer.document != null &&
                                customer.document!.length == 11)
                            ? Icons.person_outline_rounded
                            : Icons.store_outlined,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      trailing: Icon(
                        customer.id == cubit.customer?.id
                            ? Icons.check_circle_outline_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      title: Text(
                        '${customer.id} - ${customer.name}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      subtitle: Text(
                        customer.document != null &&
                                Helpers.isNumeric(customer.document)
                            ? Helpers.maskDocument(customer.document!)
                            : 'Não informado',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      onTap: () async {
                        await getIt<OrderWalletCubit>().searchCustomerHasDebit(
                            customerId: customer.id.toString());

                        final selectSuccess = await cubit.selectCustomer(
                          customer: customer,
                        );

                        if (!selectSuccess) {
                          return;
                        }

                        if (onCustomerSelected != null) {
                          onCustomerSelected!(customer);
                          return;
                        }

                        cubit.formKey.currentState?.reset();

                        router.pop();
                      },
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
