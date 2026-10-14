// Dart imports:
import 'dart:developer';

// Flutter imports:
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/products_carousel/products_carousel_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/products_carousel/products_carousel_state.dart';
import 'package:app_jspecas/modules/product/presentation/pages/search_result_table.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/carousel_products/products_carousel.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_list_filter/product_filter_modal.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_list_sort/product_sort_modal.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_list_v2.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/search_result_list/vehicle_card_info.dart';
import 'package:flash/flash_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:gap/gap.dart';
import 'package:jslabs_theme/widgets/primitives/base_error_refresh_display.dart';
import 'package:jslabs_theme/widgets/primitives/base_linear_loading_indicator.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/routes/so_route_chrome.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_button.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_states.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_list_shimmer.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/search_result_list/search_result_list_not_found.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';

class SearchResultPage extends StatefulWidget {
  final String? query;
  final String? queryType;
  final bool isRedirect;
  final String? redirectValue;
  final ProductSearchType? productSearchType;

  const SearchResultPage({
    super.key,
    this.query,
    this.queryType,
    this.isRedirect = false,
    this.redirectValue,
    this.productSearchType,
  });

  @override
  State<SearchResultPage> createState() => _SearchResultPageState();
}

class _SearchResultPageState extends State<SearchResultPage> {
  late final SearchResultCubit searchResultCubit;
  late final SearchBarCubit searchBarCubit;
  late ScrollController _scrollController;

  bool get isLicensePlateSearch {
    if (widget.productSearchType != null) {
      return widget.productSearchType == ProductSearchType.licensePlate;
    }

    return ((searchBarCubit.productSearchType ==
            ProductSearchType.licensePlate) &&
        (widget.query != null && widget.query!.isNotEmpty));
  }

  bool get isVehicleSearch {
    if (widget.productSearchType != null) {
      return widget.productSearchType == ProductSearchType.vehicle;
    }

    return ((searchBarCubit.productSearchType == ProductSearchType.vehicle) &&
        (widget.query != null && widget.query!.isNotEmpty));
  }

  bool get isRedirect {
    return widget.isRedirect;
  }

  bool get isBrandRedirect {
    return isRedirect &&
        (widget.queryType != null && widget.queryType == QueryType.brand.value);
  }

  bool get isCategoryRedirect {
    return isRedirect &&
        (widget.queryType != null &&
            widget.queryType == QueryType.category.value);
  }

  QueryType get currentQueryType {
    return QueryType.values.firstWhere(
      (element) => element.value == widget.queryType,
      orElse: () => QueryType.query,
    );
  }

  @override
  void initState() {
    super.initState();
    searchResultCubit = context.read<SearchResultCubit>();
    searchBarCubit = context.read<SearchBarCubit>();

    _scrollController = ScrollController();
    searchResultCubit.clearExtraSearchFilters();

    if (isRedirect) {
      if (isBrandRedirect) {
        searchResultCubit.fetchBrand(brandId: widget.redirectValue!);
      }

      if (isCategoryRedirect) {
        searchResultCubit.fetchCategory(categoryId: widget.redirectValue!);
      }

      searchResultCubit.setLastSearchType(currentQueryType);
      searchResultCubit.setRedirectValue(widget.redirectValue);
    }

    log('isLicensePlateSearch: $isLicensePlateSearch');
    log('isRedirect: $isRedirect');
    log('redirectValue: ${widget.redirectValue}');

    if (isRedirect ||
        (kIsWeb &&
            MediaQueryData.fromView(
                        WidgetsBinding.instance.platformDispatcher.views.single)
                    .size
                    .width >
                600)) {
      if ((widget.queryType == QueryType.companyPromotions.value ||
              (widget.redirectValue != null &&
                  widget.redirectValue!.isNotEmpty)) &&
          !isLicensePlateSearch) {
        log('searching promotions', name: 'SearchResultPage');
        if (searchBarCubit.productSearchType != ProductSearchType.all) {
          searchBarCubit.setProductSearchType(ProductSearchType.all);
        }
        searchResultCubit.searchProductsV2(
          query: widget.redirectValue!,
          queryType: currentQueryType,
          isRedirect: true,
        );
      } else if (widget.productSearchType != null &&
          isLicensePlateSearch &&
          widget.query != null &&
          widget.query!.isNotEmpty) {
        log('searching license plate', name: 'SearchResultPage');
        searchResultCubit.searchProductsByLicensePlate(
          licensePlate: widget.query!,
        );
      } else if (widget.productSearchType != null &&
          isVehicleSearch &&
          widget.query != null &&
          widget.query!.isNotEmpty) {
        log('searching vehicle', name: 'SearchResultPage');
        final vehicleSpecsFromQuery = VehicleDTO.fromUrl(widget.query!);
        searchResultCubit.searchProductsByVehicle(
          vehicleSpecs: vehicleSpecsFromQuery,
        );
      } else if (widget.query != null && widget.query!.isNotEmpty) {
        log('searching query', name: 'SearchResultPage');
        searchResultCubit.searchProductsV2(
          query: widget.query!,
          type: searchBarCubit.searchFilterType,
          queryType: currentQueryType,
        );
      }
    }

    // _scrollController.addListener(() {
    //   searchResultCubit.infiniteScrolling(_scrollController);
    // });
  }

  @override
  void dispose() {
    super.dispose();
    _scrollController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SearchResultCubit, SearchResultState>(
      listener: (context, state) {
        if (state is SearchResultError) {
          context.showFlash<bool>(
            duration: const Duration(seconds: 10),
            builder: (context, controller) {
              return CustomBar(
                message: state.message,
                icon: Icons.warning_amber_rounded,
                controller: controller,
              );
            },
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: SoColor.background,
          appBar: MaterialTheme.isCompactScreen(context) || !kIsWeb
              ? _header()
              : null,
          resizeToAvoidBottomInset: false,
          body: BlocConsumer<SearchResultCubit, SearchResultState>(
            listener: (context, state) {
              if (state is SearchResultWarning) {
                context.showFlash<bool>(
                  duration: const Duration(seconds: 10),
                  builder: (context, controller) {
                    return CustomBar(
                      message: state.message,
                      icon: Icons.warning_amber_rounded,
                      controller: controller,
                    );
                  },
                );
              }
            },
            builder: (context, state) {
              log(state.runtimeType.toString());
              if (state is SearchResultInitial) {
                return const SizedBox(
                  width: double.infinity,
                  child: SearchResultListNotFound(),
                );
              }

              if (state is SearchResultError &&
                  searchResultCubit.productListings.isEmpty) {
                return BaseErrorRefreshDisplay(
                  message: state.message,
                  onConfirm: () {
                    if (isLicensePlateSearch) {
                      searchResultCubit.searchProductsByLicensePlate(
                        licensePlate: widget.query!.replaceAll('-', ''),
                      );
                    } else {
                      searchResultCubit.searchProductsV2(
                        query: searchResultCubit.lastSearchedTerm,
                        type: searchBarCubit.searchFilterType,
                      );
                    }
                  },
                );
              }

              if (state is SearchResultEmpty) {
                return const SizedBox(
                  width: double.infinity,
                  child: SearchResultListNotFound(),
                );
              }

              if (state is SearchResultLoading &&
                  state.isFirstFetch &&
                  !state.isLoadingPrice) {
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: ProductListShimmer(),
                );
              }

              List<ProductListing> products = [];
              bool hasReachedMax = false;

              if (state is SearchResultLoading) {
                products = state.oldProducts;
              }

              if (state is SearchResultLoaded) {
                products = state.products;
                hasReachedMax = state.hasReachedMax;
              }

              if (state is SearchResultEmpty) {
                return SearchResultListNotFound(
                  query: searchResultCubit.lastSearchedTerm.isNotEmpty
                      ? widget.query
                      : searchResultCubit.lastSearchedTerm,
                );
              }

              return BaseLinearLoadingIndicatorWrapper(
                isLoading:
                    state is SearchResultLoading && !state.isLoadingPrice,
                child: Container(
                  color: SoColor.background,
                  width: double.infinity,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(
                            left: 20,
                            right: 20,
                            bottom: 20,
                          ),
                          child: SizedBox(
                            width: double.infinity,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (MaterialTheme.isCompactScreen(context)) ...[
                                  const Gap(16),
                                  if (searchResultCubit.vehicleProducts !=
                                      null) ...[
                                    SoCard(
                                      padding: const EdgeInsets.all(0),
                                      child: ExpansionTile(
                                        leading: const SoIconBubble(
                                            Icons.directions_car),
                                        title: Text(searchResultCubit
                                            .vehicleProducts!
                                            .vehicle
                                            .models
                                            .first
                                            .name),
                                        subtitle: Text(
                                            searchResultCubit
                                                .vehicleProducts!.vehicle.brand
                                                .toString(),
                                            style: const TextStyle(
                                              fontFamily: soFontFamily,
                                              fontSize: 12,
                                              color: SoColor.muted,
                                            )),
                                        collapsedBackgroundColor: SoColor.card,
                                        collapsedIconColor: SoColor.primary,
                                        iconColor: SoColor.primary,
                                        backgroundColor: SoColor.card,
                                        shape: const RoundedRectangleBorder(),
                                        collapsedShape:
                                            const RoundedRectangleBorder(),
                                        childrenPadding: const EdgeInsets.only(
                                          left: 16,
                                          right: 16,
                                          bottom: 16,
                                        ),
                                        children: [
                                          VehicleCardInfo(
                                            vehicle: searchResultCubit
                                                .vehicleProducts!.vehicle,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Gap(10),
                                  ],
                                  if (products.isNotEmpty) ...[
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Badge.count(
                                            count: searchResultCubit
                                                    .selectedProductFilters
                                                    .length +
                                                (searchResultCubit.filterTerm !=
                                                        null
                                                    ? 1
                                                    : 0),
                                            isLabelVisible: searchResultCubit
                                                    .selectedProductFilters
                                                    .isNotEmpty ||
                                                (searchResultCubit.filterTerm !=
                                                        null &&
                                                    searchResultCubit
                                                        .filterTerm!
                                                        .isNotEmpty),
                                            backgroundColor: SoColor.primary,
                                            child: SoButton(
                                              height: 44,
                                              variant: SoButtonVariant.outline,
                                              icon: Icons.filter_alt,
                                              label: 'Filtrar',
                                              onPressed: () {
                                                ProductFilterModal.show(
                                                  context,
                                                );
                                              },
                                            ),
                                          ),
                                        ),
                                        const Gap(10),
                                        Expanded(
                                          child: SoButton(
                                            height: 44,
                                            variant: SoButtonVariant.outline,
                                            icon: searchResultCubit
                                                        .sortOption !=
                                                    null
                                                ? searchResultCubit
                                                    .sortOption!.icon
                                                : Icons.sort_rounded,
                                            label: searchResultCubit
                                                        .sortOption !=
                                                    null
                                                ? searchResultCubit
                                                    .sortOption!.label
                                                : 'Ordenar',
                                            onPressed: () {
                                              ProductSortModal.show(context);
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Gap(10),
                                  ],
                                  if (searchResultCubit.totalProductCount >
                                      0) ...[
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: SelectableText.rich(
                                        TextSpan(
                                          children: [
                                            TextSpan(
                                              text:
                                                  '${MaterialTheme.isCompactScreen(context) ? searchResultCubit.allPagedProductListings.length : searchResultCubit.filteredProductListings.length}',
                                              style: const TextStyle(
                                                fontFamily: soFontFamily,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                                color: SoColor.primary,
                                              ),
                                            ),
                                            const TextSpan(
                                              text: ' produto(s)',
                                              style: TextStyle(
                                                fontFamily: soFontFamily,
                                                fontSize: 13,
                                                color: SoColor.muted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const Gap(10),
                                  ],
                                ],
                                MaterialTheme.isCompactScreen(context)
                                    ? ProductListV2(
                                        products: products,
                                        itemCount:
                                            hasReachedMax || products.length < 3
                                                ? products.length
                                                : (MaterialTheme.getScreenSize(
                                                            context) ==
                                                        ScreenSize.compact)
                                                    ? products.length + 3
                                                    : products.length + 5,
                                        showShimmer:
                                            state is SearchResultLoading,
                                      )
                                    : SearchResultTable(
                                        products:
                                            searchResultCubit.productListings,
                                        currentQueryType: currentQueryType,
                                        redirectValue: widget.redirectValue,
                                      ),
                                if (searchResultCubit.containsError &&
                                    searchResultCubit
                                        .productListings.isNotEmpty)
                                  BaseErrorRefreshDisplay(
                                    message: 'Erro ao carregar produtos',
                                    onConfirm: () {
                                      searchResultCubit.searchProductsV2(
                                        autoFetch: true,
                                        type: searchBarCubit.searchFilterType,
                                        query:
                                            searchResultCubit.lastSearchedTerm,
                                      );
                                    },
                                  ),
                                const Gap(18),
                                if (!hasReachedMax &&
                                    MaterialTheme.isCompactScreen(context))
                                  _searchMoreButton(
                                    state: state,
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const Gap(18),
                        // Center(
                        //   child: ConstrainedBox(
                        //     constraints: MaterialTheme.getScreenSize(context) !=
                        //             ScreenSize.compact
                        //         ? const BoxConstraints(
                        //             maxWidth: 1434,
                        //           )
                        //         : const BoxConstraints(),
                        //     child: BlocProvider(
                        //       create: (_) => ProductsCarouselCubit(
                        //         partnumber: products.firstOrNull?.partNumber,
                        //         query: widget.query,
                        //       ),
                        //       child: const _SimilarCarouselWidget(),
                        //     ),
                        //   ),
                        // ),
                        // const Gap(22),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _searchMoreButton({
    required SearchResultState state,
  }) {
    if (state is! SearchResultLoaded || state.products.isEmpty) {
      return const SizedBox.shrink();
    }
    return SoButton(
      variant: SoButtonVariant.secondary,
      icon: Icons.add,
      label: 'Buscar por mais resultados',
      onPressed: state is SearchResultLoading
          ? null
          : () {
              searchResultCubit.loadNextPage();
            },
    );
  }

  /// Topo do kit no lugar do SearchTopBar: voltar (limpando a busca, como
  /// antes), lupa para a tela de busca e o botão do carrinho.
  PreferredSizeWidget _header() {
    final spec = soChromeFor(name: AppRoutes.productSearch.name);

    SoHeader topo(String title, {String? subtitle}) => SoHeader(
          title: title,
          subtitle: subtitle,
          kind: spec.kind,
          showBack: spec.showBack,
          onBack: () {
            context.pop();
            searchBarCubit.searchResultFocusNode.unfocus();
            searchBarCubit.resetHistory();
            searchBarCubit.controller.clear();
          },
          actions: [
            SoHeaderAction(
              id: 'search',
              icon: Icons.search_rounded,
              label: 'Buscar produtos',
              onTap: () => context.pushNamed(AppRoutes.search.name),
            ),
          ],
          mark: const Hero(
            tag: 'order_wallet_button',
            child: OrderWalletButton(),
          ),
        );

    if (!isRedirect) {
      final termo = searchBarCubit.controller.text;
      return topo(spec.title, subtitle: termo.isEmpty ? null : termo);
    }

    // Marca/categoria: o título vem da API.
    return PreferredSize(
      preferredSize: topo(spec.title).preferredSize,
      child: FutureBuilder(
        future: searchResultCubit.fetchCategoryOrBrand(
          brandId: currentQueryType == QueryType.brand
              ? widget.redirectValue
              : null,
          categoryId: currentQueryType == QueryType.category
              ? widget.redirectValue
              : null,
        ),
        builder: (context, data) {
          String title = '';
          if (currentQueryType == QueryType.promotions ||
              currentQueryType == QueryType.companyPromotions) {
            title = 'Promoções';
          } else {
            if (data.connectionState == ConnectionState.done) {
              title = data.data?.$1?.description ??
                  data.data?.$2?.description ??
                  '';
            }
          }
          return topo(title.isNotEmpty ? title : spec.title);
        },
      ),
    );
  }
}

// ignore: unused_element
class _SimilarCarouselWidget extends StatelessWidget {
  const _SimilarCarouselWidget();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductsCarouselCubit, ProductsCarouselState>(
      builder: (context, stateCarousel) {
        return ProductsCarousel(
          isLoading: stateCarousel is ProductsCarouselLoading,
          listProducts: stateCarousel is ProductsCarouselLoaded
              ? stateCarousel.listProducts
              : [],
        );
      },
    );
  }
}
