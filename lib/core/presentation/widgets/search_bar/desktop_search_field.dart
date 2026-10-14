// Flutter imports:

import 'package:app_jspecas/core/presentation/widgets/search_bar/product_search_type_tabs.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:brasil_fields/brasil_fields.dart';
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
import 'package:app_jspecas/core/routes/app_router.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_cubit.dart';

class DesktopSearchField extends StatefulWidget {
  const DesktopSearchField({super.key});

  @override
  State<DesktopSearchField> createState() => _DesktopSearchFieldState();
}

class _DesktopSearchFieldState extends State<DesktopSearchField> {
  late final SearchBarCubit cubit;
  late final SearchResultCubit searchResultCubit;
  late final GlobalKey<FormFieldState<String>> _webSearchFieldKey;

  MenuController? menuController;

  bool get isValidLicensePlate =>
      cubit.controller.text.length == 8 &&
      cubit.controller.text.contains('-') &&
      cubit.controller.text.contains(RegExp(r'[A-Z]'));

  bool isShowingWarning = false;

  @override
  void initState() {
    super.initState();

    cubit = context.read<SearchBarCubit>();
    searchResultCubit = context.read<SearchResultCubit>();

    _webSearchFieldKey = GlobalKey<FormFieldState<String>>();

    cubit.controller.addListener(() {
      if (cubit.productSearchType == ProductSearchType.licensePlate) {
        if (!mounted) return;
        setState(() {});
      }
    });

    cubit.webSearchBarFocusNode.addListener(() {
      if (cubit.webSearchBarFocusNode.hasFocus &&
          !(menuController?.isOpen ?? false)) {
        menuController!.open();
      }
    });
  }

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

  void _search(
    String query, {
    MenuController? controller,
    ProductSearchType? type,
    VehicleDTO? vehicleSpecs,
  }) {
    if (_lastSearchHasAlreadyBeenSearched(
      query: query,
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

    if (cubit.productSearchType == ProductSearchType.all &&
        !cubit.validateQuery(query)) {
      return;
    }
    cubit.setInitialQuery(query);
    if ((type ?? cubit.productSearchType) == ProductSearchType.licensePlate) {
      cubit.setProductSearchType(ProductSearchType.licensePlate);
    } else if ((type ?? cubit.productSearchType) == ProductSearchType.vehicle) {
      cubit.setProductSearchType(
        ProductSearchType.vehicle,
        vehicleDTO: vehicleSpecs,
        initFields: false,
      );
    }
    cubit.addSearchHistory(
      query: query,
      type: type ?? cubit.productSearchType,
    );

    while (context.canPop()) {
      context.pop();
    }

    if (type == ProductSearchType.vehicle) {
      GoRouter.of(context).pushRoute(
        AppRoutes.productSearch,
        queryParameters: {
          'tipo_produto': type?.value ?? cubit.productSearchType.value,
          'tipo_filtro': cubit.searchFilterType.value,
          'tipo_busca': QueryType.query.value,
          'termo': vehicleSpecs?.urlName,
        },
      );
    } else {
      GoRouter.of(context).pushRoute(
        AppRoutes.productSearch,
        queryParameters: {
          'tipo_produto': type?.value ?? cubit.productSearchType.value,
          'tipo_filtro': cubit.searchFilterType.value,
          'tipo_busca': QueryType.query.value,
          'termo': query,
        },
      );
    }
    if (controller != null && controller.isOpen) {
      controller.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SearchBarCubit, SearchBarState>(
      listener: (context, state) {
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
        return SizedBox(
          height: 56,
          child: Row(
            children: [
              Expanded(
                child: MenuAnchor(
                  builder: (context, controller, child) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      menuController = controller;
                    });
                    return Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              if (cubit.productSearchType ==
                                  ProductSearchType.all) {
                                return;
                              }
                              cubit.dropdownController.show();
                              if (controller.isOpen) {
                                controller.close();
                              } else {
                                controller.open();
                              }
                            },
                            child: TextField(
                              enabled: cubit.productSearchType !=
                                  ProductSearchType.vehicle,
                              focusNode: cubit.webSearchBarFocusNode,
                              key: _webSearchFieldKey,
                              decoration: InputDecoration(
                                contentPadding: const EdgeInsets.only(
                                  left: 22,
                                  right: 0,
                                ),
                                enabledBorder: const OutlineInputBorder(
                                  borderSide: BorderSide.none,
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(28),
                                    bottomLeft: Radius.circular(28),
                                  ),
                                ),
                                focusedBorder: const OutlineInputBorder(
                                  borderSide: BorderSide.none,
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(28),
                                    bottomLeft: Radius.circular(28),
                                  ),
                                ),
                                disabledBorder: const OutlineInputBorder(
                                  borderSide: BorderSide.none,
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(28),
                                    bottomLeft: Radius.circular(28),
                                  ),
                                ),
                                hintText: 'Buscar produtos',
                                hintStyle: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        color: cubit.productSearchType ==
                                                ProductSearchType.all
                                            ? Theme.of(context)
                                                .colorScheme
                                                .secondaryContainer
                                            : Theme.of(context)
                                                .colorScheme
                                                .secondaryContainer
                                                .withOpacity(0.5)),
                                filled: true,
                                fillColor:
                                    Theme.of(context).colorScheme.outline,
                                prefix: cubit.controller.text.isNotEmpty
                                    ? Helpers.searchBarLeading(
                                        cubit.productSearchType,
                                        context,
                                        enabled: cubit.productSearchType ==
                                                ProductSearchType.licensePlate
                                            ? isValidLicensePlate
                                            : cubit.controller.text.isNotEmpty,
                                      )
                                    : null,
                              ),
                              autofocus: false,
                              inputFormatters: [
                                if (cubit.productSearchType ==
                                    ProductSearchType.licensePlate)
                                  PlacaVeiculoInputFormatter(),
                              ],
                              onChanged: (query) {
                                cubit.onQueryChanged(query);
                              },
                              onSubmitted: (value) {
                                _search(value, controller: controller);
                              },
                              controller: cubit.controller,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: cubit.productSearchType ==
                                  ProductSearchType.vehicle
                              ? null
                              : () async {
                                  _search(
                                    cubit.controller.text,
                                    controller: controller,
                                    type: cubit.productSearchType,
                                    vehicleSpecs: cubit.vehicleDTO,
                                  );
                                },
                          borderRadius: const BorderRadius.only(
                            topRight: Radius.circular(22),
                            bottomRight: Radius.circular(22),
                          ),
                          child: Container(
                            height: 48,
                            width: 74,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              border: Border.all(
                                color: Theme.of(context).colorScheme.outline,
                              ),
                              borderRadius: const BorderRadius.only(
                                topRight: Radius.circular(24),
                                bottomRight: Radius.circular(24),
                              ),
                            ),
                            child: Hero(
                              tag: 'search',
                              child: Icon(
                                Icons.search,
                                color: Theme.of(context)
                                    .colorScheme
                                    .secondaryContainer,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                  menuChildren: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ProductSearchTypeTabs(
                            isValidLicensePlate: isValidLicensePlate,
                            menuController: menuController,
                          ),
                          // Text(
                          //   'Tipo de busca',
                          //   style: Theme.of(context).textTheme.bodySmall,
                          // ),
                          // const Gap(8),
                          // SizedBox(
                          //   width: Helpers.getSearchBarWidth(context),
                          //   child: SingleChildScrollView(
                          //     scrollDirection: Axis.horizontal,
                          //     child: Row(
                          //       mainAxisAlignment:
                          //           MainAxisAlignment.spaceBetween,
                          //       children: ProductSearchType.values.map(
                          //         (type) {
                          //           return Padding(
                          //             padding: const EdgeInsets.only(right: 8),
                          //             child: BaseChip(
                          //               showHoverEffect: true,
                          //               icon: type.icon,
                          //               label: type.label,
                          //               isSelected:
                          //                   cubit.productSearchType == type,
                          //               onTap: () {
                          //                 cubit.setProductSearchType(
                          //                   type,
                          //                   clear: true,
                          //                 );
                          //               },
                          //             ),
                          //           );
                          //         },
                          //       ).toList(),
                          //     ),
                          //   ),
                          // ),
                          // const Gap(8),
                          // AnimatedCrossFade(
                          //   duration: const Duration(milliseconds: 300),
                          //   crossFadeState: cubit.productSearchType ==
                          //           ProductSearchType.licensePlate
                          //       ? CrossFadeState.showFirst
                          //       : CrossFadeState.showSecond,
                          //   layoutBuilder: (topChild, topChildKey, bottomChild,
                          //           bottomChildKey) =>
                          //       topChild,
                          //   firstChild: _licencePlateField(context),
                          //   secondChild: const SizedBox.shrink(),
                          // ),
                          // const Gap(8),
                          // AnimatedCrossFade(
                          //   duration: const Duration(milliseconds: 300),
                          //   crossFadeState:
                          //       cubit.productSearchType == ProductSearchType.all
                          //           ? CrossFadeState.showFirst
                          //           : CrossFadeState.showSecond,
                          //   layoutBuilder: (topChild, topChildKey, bottomChild,
                          //           bottomChildKey) =>
                          //       topChild,
                          //   firstChild: Column(
                          //     crossAxisAlignment: CrossAxisAlignment.start,
                          //     children: [
                          //       Text(
                          //         'Filtros',
                          //         style: Theme.of(context).textTheme.bodySmall,
                          //       ),
                          //       const Gap(8),
                          //       SizedBox(
                          //         width: Helpers.getSearchBarWidth(context),
                          //         child: SingleChildScrollView(
                          //           scrollDirection: Axis.horizontal,
                          //           child: Row(
                          //             mainAxisAlignment:
                          //                 MainAxisAlignment.spaceBetween,
                          //             children:
                          //                 SearchProductListingType.values.map(
                          //               (filter) {
                          //                 return Padding(
                          //                   padding:
                          //                       const EdgeInsets.only(right: 8),
                          //                   child: BaseChip(
                          //                     showHoverEffect: true,
                          //                     icon: filter.icon,
                          //                     label: filter.name,
                          //                     isSelected:
                          //                         cubit.searchFilterType ==
                          //                             filter,
                          //                     onTap: () {
                          //                       cubit.setSearchFilterType(
                          //                         filter,
                          //                       );
                          //                     },
                          //                   ),
                          //                 );
                          //               },
                          //             ).toList(),
                          //           ),
                          //         ),
                          //       ),
                          //     ],
                          //   ),
                          //   secondChild: const SizedBox.shrink(),
                          // ),
                          if (cubit.filteredSearchHistory.isNotEmpty) ...[
                            const Gap(16),
                            Text(
                              'Histórico de busca',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            SizedBox(
                              height: MediaQuery.sizeOf(context).height * 0.3,
                              child: SingleChildScrollView(
                                child: Column(
                                  children: cubit.filteredSearchHistory.map(
                                    (search) {
                                      return ListTile(
                                        contentPadding: const EdgeInsets.all(0),
                                        leading: Icon(
                                          search.searchType !=
                                                  ProductSearchType.all
                                              ? search.searchType.icon
                                              : Icons.history,
                                          size: 24,
                                        ),
                                        title: Text(
                                          search.product,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                fontSize: 16,
                                              ),
                                        ),
                                        onTap: () {
                                          if (!cubit
                                              .validateQuery(search.product)) {
                                            return;
                                          }

                                          _search(
                                            search.product,
                                            controller: menuController,
                                            type: search.searchType,
                                            vehicleSpecs: search.vehicleSpecs,
                                          );
                                        },
                                        trailing: TextButton(
                                          onPressed: () async {
                                            await cubit.removeSearchHistory(
                                              productSearchHistory: search,
                                            );
                                          },
                                          child: Text(
                                            'Remover',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .primary,
                                                ),
                                          ),
                                        ),
                                      );
                                    },
                                  ).toList(),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
