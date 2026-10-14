// Flutter imports:

import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/bloc/home_content_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_shipping/order_shipping_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/product_details/product_details_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_cubit.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flash/flash_helper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

// Project imports:

import 'package:jslabs_theme/widgets/primitives/base_error_refresh_display.dart';

import 'package:jslabs_theme/widgets/primitives/base_text_form_field.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/company/presentation/bloc/company_selector_cubit.dart';
import 'package:app_jspecas/modules/company/presentation/bloc/company_selector_state.dart';
import 'package:app_jspecas/modules/company/presentation/widgets/company_list_shimmer.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class CompanySelector extends StatefulWidget {
  final String? title;
  final bool changeStockCompany;
  final Function(Company company)? onCompanySelected;
  const CompanySelector({
    super.key,
    this.title,
    this.onCompanySelected,
    this.changeStockCompany = true,
  });

  @override
  State<CompanySelector> createState() => _CompanySelectorState();

  static Future<void> show({
    required BuildContext context,
    String? title,
    Function(Company company)? onCompanySelected,
    bool changeStockCompany = true,
  }) async {
    await showModalBottomSheet(
      isScrollControlled: true,
      showDragHandle: true,
      context: context,
      builder: (context) {
        return CompanySelector(
          title: title,
          onCompanySelected: onCompanySelected,
          changeStockCompany: changeStockCompany,
        );
      },
    );
  }
}

class _CompanySelectorState extends State<CompanySelector> {
  late final CompanySelectorCubit cubit;

  @override
  void initState() {
    super.initState();

    cubit = context.read<CompanySelectorCubit>();
    cubit.loadCompanies();
  }

  @override
  Widget build(BuildContext context) {
    final router = GoRouter.of(context);
    return BaseModalBottomSheet(
      icon: MaterialTheme.getScreenSize(context) != ScreenSize.compact
          ? null
          : Icons.store_outlined,
      title: widget.title ?? 'Escolha a Empresa',
      child: BlocBuilder<CompanySelectorCubit, CompanySelectorState>(
          builder: (context, state) {
        if (state is CompanySelectorLoading) {
          return const Center(
            child: CompanyListShimmer(),
          );
        }

        if (state is CompanySelectorError) {
          return BaseErrorRefreshDisplay(
            message: 'Erro ao carregar empresas',
            onConfirm: () {
              cubit.loadCompanies();
            },
          );
        }

        if (state is CompanySelectorLoaded) {
          return Column(
            children: [
              BaseTextFormField(
                hintText: 'Buscar empresa',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                ),
                controller: cubit.searchController,
                onChanged: (value) {
                  if (value.isEmpty) return;
                  cubit.onCompanySearchChanged(value);
                },
                decoration: BaseTextFormFieldDecorationType.outlined,
              ),
              SizedBox(
                height: 250,
                child: ListView.builder(
                  itemCount: state.companies.length,
                  itemBuilder: (context, index) {
                    final company = state.companies[index];

                    return ListTile(
                      title: Text(company.fantasyName),
                      trailing: company.pricingTableId != 0 &&
                              widget.changeStockCompany
                          ? Icon(
                              company.id == cubit.selectedCompany?.id
                                  ? Icons.check_circle_outline_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              color: Theme.of(context).colorScheme.primary,
                            )
                          : null,
                      onTap: () async {
                        if (!widget.changeStockCompany) {
                          if (widget.onCompanySelected != null) {
                            widget.onCompanySelected!(company);
                          }
                          return;
                        }
                        if (company.pricingTableId == 0) {
                          context.showFlash<bool>(
                            duration: const Duration(seconds: 10),
                            builder: (context, controller) {
                              return CustomBar(
                                title: 'Atenção',
                                message:
                                    'A Empresa ${company.fantasyName} não possui tabela de preços cadastrada.',
                                icon: Icons.warning_amber_rounded,
                                controller: controller,
                              );
                            },
                          );
                          return;
                        }

                        bool confirm = false;

                        if (company.id != cubit.selectedCompany?.id) {
                          await showDialog(
                            context: context,
                            builder: (context) {
                              return AlertDialog(
                                title: const Text('Atenção'),
                                content: const Text(
                                  'Deseja realmente trocar de empresa?'
                                  ' Se houver um pedido em andamento, é possivel que os valores dos produtos sejam alterados.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                    },
                                    child: const Text('Não'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      confirm = true;
                                      Navigator.of(context).pop();
                                    },
                                    child: const Text('Sim'),
                                  ),
                                ],
                              );
                            },
                          );
                        }

                        if (!confirm) return;

                        getIt<HomeContentCubit>().refreshHome();

                        await cubit.selectCompany(
                          company: company,
                          updateWallet: confirm,
                        );

                        if (widget.onCompanySelected != null) {
                          widget.onCompanySelected!(company);
                          return;
                        }

                        if (Helpers.getCurrentUrlPath(null)
                            .contains('/produtos/busca')) {
                          final searchCubit = getIt<SearchResultCubit>();
                          final barCubit = getIt<SearchBarCubit>();

                          if (barCubit.controller.text.isNotEmpty) {
                            searchCubit.searchProductsV2(
                                type: barCubit.searchFilterType,
                                query: barCubit.controller.text);
                          }
                        }

                        if (Helpers.getCurrentUrlPath(null)
                            .contains('/carrinho')) {
                          final shippingCubit = getIt<OrderShippingCubit>();

                          await shippingCubit.generateSimulateShipping();
                        }

                        if (Helpers.getCurrentUrlPath(null)
                            .contains('/produtos/')) {
                          final productDetailsCubit =
                              getIt<ProductDetailsCubit>();

                          await productDetailsCubit.loadProduct(
                            productId: productDetailsCubit.product?.id ?? '',
                          );
                        }

                        if (!context.mounted) return;
                        if (MaterialTheme.getScreenSize(context) ==
                            ScreenSize.compact) {
                          router.pop();
                        }
                      },
                    );
                  },
                ),
              ),
            ],
          );
        }

        return const Center(
          child: Text('Erro ao carregar empresas'),
        );
      }),
    );
  }
}
