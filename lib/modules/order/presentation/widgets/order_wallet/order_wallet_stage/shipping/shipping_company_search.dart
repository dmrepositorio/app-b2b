// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

// Project imports:

import 'package:jslabs_theme/widgets/primitives/base_text_form_field.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_selector_shimmer.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class ShippingCompanySearch extends StatelessWidget {
  const ShippingCompanySearch({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderWalletCubit>();
    final router = GoRouter.of(context);
    return BaseModalBottomSheet(
      title: 'Buscar Transportadora',
      icon: Icons.local_shipping_outlined,
      topPadding: MaterialTheme.getScreenSize(context) != ScreenSize.compact,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BaseTextFormField(
            hintText: 'Razão Social ou CNPJ',
            prefixIcon: const Icon(
              Icons.search_rounded,
            ),
            controller: cubit.shippingCompanySearchController,
            onChanged: (value) {
              if (value.isEmpty) return;
              cubit.onCompanySearchChanged(value);
            },
            decoration: BaseTextFormFieldDecorationType.outlined,
          ),
          BlocBuilder<OrderWalletCubit, OrderWalletState>(
            builder: (context, state) {
              if (state is OrderWalletInitial ||
                  cubit.shippingCompanies.isEmpty &&
                      state is! OrderWalletLoading) {
                return const SizedBox.shrink();
              }

              if (state is OrderWalletLoading) {
                return const Center(
                  child: CustomerSelectorShimmer(
                    itemCount: 4,
                  ),
                );
              }

              return SizedBox(
                height: 300,
                child: ListView.builder(
                  itemCount: cubit.shippingCompanies.length,
                  shrinkWrap: true,
                  itemBuilder: (context, index) {
                    final shippingCompany = cubit.shippingCompanies[index];
                    return ListTile(
                      leading: Icon(
                        (shippingCompany.document != null &&
                                shippingCompany.document!.isNotEmpty &&
                                shippingCompany.document!.length == 11)
                            ? Icons.person_outline_rounded
                            : Icons.store_outlined,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      trailing: Icon(
                        shippingCompany.id ==
                                cubit.order?.orderHeader.orderShipping
                                    ?.shippingCompany?.id
                            ? Icons.check_circle_outline_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      title: Text(
                        shippingCompany.corporateName!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      subtitle: Text(
                        shippingCompany.document != null &&
                                shippingCompany.document!.isNotEmpty &&
                                Helpers.isNumeric(shippingCompany.document)
                            ? Helpers.maskDocument(shippingCompany.document!)
                            : 'Não informado',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      onTap: () async {
                        await cubit.selectShippingCompany(
                          shippingCompany: shippingCompany,
                        );
                        if (!context.mounted) return;
                        if (MaterialTheme.getScreenSize(context) ==
                            ScreenSize.compact) {
                          router.pop();
                        }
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
