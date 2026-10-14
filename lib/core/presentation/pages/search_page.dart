// Flutter imports:
import 'package:app_jspecas/core/presentation/widgets/search_bar/product_search_type_tabs.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:flash/flash_helper.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_state.dart';
import 'package:app_jspecas/core/presentation/widgets/so_chrome_scaffold.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/routes/so_route_chrome.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_button.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_cubit.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final SearchBarCubit cubit;

  bool get isValidLicensePlate =>
      cubit.controller.text.length == 8 &&
      cubit.controller.text.contains('-') &&
      cubit.controller.text.contains(RegExp(r'[A-Z]'));

  bool isShowingWarning = false;

  final _campoKey = GlobalKey();

  bool _lastSearchHasAlreadyBeenSearched({
    required String query,
  }) {
    final currentRoute = Helpers.getCurrentUrlPath(context);
    if (cubit.initialQuery == null || query.isEmpty) {
      return false;
    }
    if (cubit.initialQuery == query &&
        (currentRoute.contains('busca') ||
            currentRoute.contains('productSearch'))) {
      return true;
    }

    return false;
  }

  @override
  void initState() {
    cubit = context.read<SearchBarCubit>();

    cubit.controller.addListener(() {
      if (cubit.productSearchType == ProductSearchType.licensePlate) {
        if (!mounted) return;
        setState(() {});
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => _focarBusca());

    super.initState();
  }

  /// O SoSearchField não tem autofocus: foca o campo dele ao abrir a busca,
  /// como o SearchBar antigo fazia.
  void _focarBusca() {
    if (!mounted) return;
    void visitar(Element element) {
      final alvo = element.widget;
      if (alvo is EditableText) {
        alvo.focusNode.requestFocus();
        return;
      }
      element.visitChildren(visitar);
    }

    _campoKey.currentContext?.visitChildElements(visitar);
  }

  void _buscar(String value, SearchResultCubit searchResultCubit) {
    if (!cubit.validateQuery(value)) return;
    if (_lastSearchHasAlreadyBeenSearched(
      query: value,
    )) {
      if (isShowingWarning) {
        return;
      }
      isShowingWarning = true;
      context
          .showFlash<bool>(
        duration: const Duration(seconds: 10),
        builder: (context, controller) {
          return CustomBar(
            title: 'Atenção',
            message: 'Você já pesquisou por esse termo.',
            icon: Icons.warning_amber_rounded,
            controller: controller,
          );
        },
      )
          .then((_) {
        setState(() {
          isShowingWarning = false;
        });
      });

      return;
    }
    searchResultCubit.searchProductsV2(
      type: cubit.searchFilterType,
      query: value,
    );

    while (context.canPop()) {
      context.pop();
    }
    context.pushNamed(
      AppRoutes.productSearch.name,
      queryParameters: {'query': value},
    );
  }

  @override
  Widget build(BuildContext context) {
    final searchResultCubit = context.read<SearchResultCubit>();
    return BlocConsumer<SearchBarCubit, SearchBarState>(
      listener: (context, state) async {
        if (state is SearchBarError) {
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
        final leading = Helpers.searchBarLeading(
          cubit.productSearchType,
          context,
          enabled: cubit.controller.text.isNotEmpty,
        );
        return PopScope(
          canPop: true,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) {
              FocusManager.instance.primaryFocus?.unfocus();
            }
          },
          child: SoChromeScaffold(
            spec: soChromeFor(name: AppRoutes.search.name),
            backgroundColor: SoColor.background,
            onBack: () {
              cubit.searchResultFocusNode.unfocus();
              if (context.canPop()) context.pop();
            },
            footerItems: soBuildHomeFooterItems(
              context,
              location: AppRoutes.search.path,
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
                  child: Row(
                    children: [
                      if (leading != null) ...[
                        leading,
                        const Gap(6),
                      ],
                      Expanded(
                        child: KeyedSubtree(
                          key: _campoKey,
                          child: SoSearchField(
                            hint: 'Buscar produtos',
                            controller: cubit.controller,
                            onChanged: cubit.productSearchType ==
                                    ProductSearchType.vehicle
                                ? null
                                : cubit.onQueryChanged,
                            onSubmitted: cubit.productSearchType ==
                                    ProductSearchType.vehicle
                                ? null
                                : (value) => _buscar(value, searchResultCubit),
                          ),
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: child,
                          );
                        },
                        child: state is SearchBarLoaded &&
                                state.initialQuery != null &&
                                state.initialQuery!.isNotEmpty
                            ? IconButton(
                                tooltip: 'Limpar busca',
                                onPressed: () {
                                  cubit.controller.clear();
                                  cubit.resetHistory();
                                  cubit.setInitialQuery('');
                                },
                                icon: const Icon(
                                  Icons.close_rounded,
                                  color: SoColor.muted,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      const Hero(
                        tag: 'order_wallet_button',
                        child: OrderWalletButton(
                          shoudReplace: true,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
              child: Column(
                children: [
                  ProductSearchTypeTabs(
                    isValidLicensePlate: isValidLicensePlate,
                  ),
                  const Gap(16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: cubit.filteredSearchHistory.isEmpty
                        ? const SoNotice(
                            icon: Icons.history_rounded,
                            text: 'Nenhum histórico de busca',
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (cubit.filteredSearchHistory.isNotEmpty) ...[
                                const Gap(8),
                                const SoSectionLabel('Histórico de busca'),
                                const Gap(10),
                              ],
                              SoCard(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 4,
                                ),
                                child: ListView.separated(
                                padding: const EdgeInsets.all(0),
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: cubit.filteredSearchHistory.length,
                                itemBuilder: (context, index) {
                                  final search =
                                      cubit.filteredSearchHistory[index];
                                  return ListTile(
                                    contentPadding: const EdgeInsets.all(0),
                                    leading: SoIconBubble(
                                      search.searchType != ProductSearchType.all
                                          ? search.searchType.icon
                                          : Icons.history,
                                    ),
                                    title: Text(
                                      search.product,
                                      style: const TextStyle(
                                        fontFamily: soFontFamily,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: SoColor.ink,
                                      ),
                                    ),
                                    onTap: () {
                                      if (cubit.productSearchType ==
                                              ProductSearchType.all &&
                                          !cubit
                                              .validateQuery(search.product)) {
                                        return;
                                      }

                                      if (_lastSearchHasAlreadyBeenSearched(
                                        query: search.product,
                                      )) {
                                        if (isShowingWarning) {
                                          return;
                                        }
                                        isShowingWarning = true;
                                        context
                                            .showFlash<bool>(
                                          duration: const Duration(seconds: 10),
                                          builder: (context, controller) {
                                            return CustomBar(
                                              title: 'Atenção',
                                              message:
                                                  'Você já pesquisou por esse termo.',
                                              icon: Icons.warning_amber_rounded,
                                              controller: controller,
                                            );
                                          },
                                        )
                                            .then((_) {
                                          setState(() {
                                            isShowingWarning = false;
                                          });
                                        });

                                        return;
                                      }

                                      cubit.setInitialQuery(search.product);

                                      if (search.searchType ==
                                          ProductSearchType.licensePlate) {
                                        cubit.setProductSearchType(
                                          ProductSearchType.licensePlate,
                                        );
                                        searchResultCubit
                                            .searchProductsByLicensePlate(
                                          licensePlate: search.product,
                                        );
                                      } else if (search.searchType ==
                                          ProductSearchType.vehicle) {
                                        cubit.setProductSearchType(
                                          ProductSearchType.vehicle,
                                          vehicleDTO: search.vehicleSpecs,
                                        );
                                        searchResultCubit
                                            .searchProductsByVehicle(
                                          vehicleSpecs: search.vehicleSpecs!,
                                        );
                                      } else {
                                        cubit.setProductSearchType(
                                          ProductSearchType.all,
                                        );
                                        searchResultCubit.searchProductsV2(
                                          type: cubit.searchFilterType,
                                          query: search.product,
                                        );
                                      }

                                      while (context.canPop()) {
                                        context.pop();
                                      }
                                      context.pushNamed(
                                        AppRoutes.productSearch.name,
                                        queryParameters: {
                                          'query': search.product
                                        },
                                      );
                                    },
                                    onLongPress: () async {
                                      final confirm = await showDialog(
                                        context: context,
                                        builder: (context) {
                                          return AlertDialog(
                                            title: const Text(
                                                'Remover histórico de busca'),
                                            content: Text(
                                              'Deseja remover a busca por ${search.product}?',
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.of(context)
                                                      .pop(false);
                                                },
                                                child: const Text('Cancelar'),
                                              ),
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.of(context)
                                                      .pop(true);
                                                },
                                                child: const Text('Remover'),
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                      if (!confirm) return;
                                      cubit.removeSearchHistory(
                                        productSearchHistory: search,
                                      );
                                    },
                                    trailing: search.searchType ==
                                            ProductSearchType.vehicle
                                        ? null
                                        : GestureDetector(
                                            onTap: () {
                                              if (search.searchType ==
                                                  ProductSearchType
                                                      .licensePlate) {
                                                cubit.setProductSearchType(
                                                  ProductSearchType
                                                      .licensePlate,
                                                );
                                                cubit.setSearchTerm(
                                                    search.product);
                                              } else if (search.searchType ==
                                                  ProductSearchType.all) {
                                                cubit.setProductSearchType(
                                                  ProductSearchType.all,
                                                );
                                              }
                                              cubit.setSearchTerm(
                                                  search.product);
                                            },
                                            child: const Icon(
                                              Icons.north_west_rounded,
                                              size: 22,
                                              color: SoColor.muted,
                                            ),
                                          ),
                                  );
                                },
                                separatorBuilder: (context, index) =>
                                    const Divider(
                                  height: 1,
                                  color: SoColor.border,
                                ),
                                ),
                              ),
                              const Gap(16),
                            ],
                          ),
                  ),
                ],
              ),
            ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
