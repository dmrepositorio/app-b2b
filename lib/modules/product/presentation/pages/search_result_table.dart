import 'dart:async';
import 'dart:developer';

import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_states.dart';
import 'package:app_jspecas/modules/product/presentation/pages/search_result_data_table_source.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_list_sort/product_sort_modal.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/search_result_list/vehicle_card_info.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:jslabs_theme/widgets/primitives/base_card.dart';

class SearchResultTable extends StatefulWidget {
  final List<ProductListing> products;
  final String? redirectValue;
  final QueryType currentQueryType;

  const SearchResultTable({
    super.key,
    required this.products,
    required this.redirectValue,
    required this.currentQueryType,
  });

  @override
  State<SearchResultTable> createState() => _SearchResultTableState();
}

class _SearchResultTableState extends State<SearchResultTable> {
  late final SearchResultCubit cubit;
  late final SearchBarCubit searchBarCubit;

  SearchResultDataTableSource get productsTableSource =>
      SearchResultDataTableSource(
        products: cubit.filteredProductListings,
        context: context,
        isLoadingPrice: false,
      );

  int get _pageSize => 10;

  int get rowCount => cubit.productListings.length;

  int get maxPages => (rowCount / _pageSize).ceil();

  int _currentPage = 0;

  Timer? _searchDebouncer;

  List<ProductListing> get displayedProducts => cubit.filteredProductListings
      .skip((_currentPage) * _pageSize)
      .take(_pageSize)
      .toList();

  @override
  void initState() {
    cubit = context.read<SearchResultCubit>();
    searchBarCubit = context.read<SearchBarCubit>();

    super.initState();
  }

  void _sortTable(ProductSortOpton option) {
    cubit.sortTable(option);
    cubit.paginateProducts(
      products: displayedProducts,
    );
  }

  TextStyle? get _headerTextStyle =>
      Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.secondaryContainer,
            letterSpacing: 0.9,
          );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 1820,
        ),
        child: BlocBuilder<SearchResultCubit, SearchResultState>(
          builder: (context, state) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (searchBarCubit.productSearchType ==
                              ProductSearchType.licensePlate &&
                          cubit.vehicleProducts?.vehicle != null) ...[
                        SelectableText.rich(
                          TextSpan(
                            text: 'Veículo',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                        const Gap(16),
                        BaseCard(
                          child: VehicleCardInfo(
                            vehicle: cubit.vehicleProducts!.vehicle,
                          ),
                        ),
                        const Gap(16),
                      ],
                      Row(
                        children: [
                          SelectableText.rich(
                            TextSpan(
                              text: 'Filtros',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ),
                          const Spacer(),
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 300),
                            opacity: cubit.hasFilters ? 1 : 0,
                            child: TextButton(
                              child: Text(
                                'Limpar filtros',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                    ),
                              ),
                              onPressed: () {
                                cubit.clearFilters(paginated: true);
                              },
                            ),
                          ),
                        ],
                      ),
                      const Gap(16),
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxHeight: 40,
                        ),
                        child: SearchBar(
                          hintText: 'Filtrar por palavra-chave',
                          hintStyle: WidgetStateProperty.all(
                            Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color:
                                      Theme.of(context).colorScheme.secondary,
                                ),
                          ),
                          backgroundColor: WidgetStateProperty.all(
                            Theme.of(context).colorScheme.outline,
                          ),
                          elevation: WidgetStateProperty.all(0),
                          controller: cubit.filterSearchController,
                          onChanged: (value) {
                            if (_searchDebouncer?.isActive ?? false) {
                              _searchDebouncer!.cancel();
                            }

                            _searchDebouncer = Timer(
                              const Duration(milliseconds: 500),
                              () {
                                cubit.setFilterTerm(
                                  value,
                                  paginated: true,
                                );
                              },
                            );
                          },
                          trailing: [
                            IconButton(
                              icon: Icon(
                                Icons.search,
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                              onPressed: () {},
                            ),
                          ],
                        ),
                      ),
                      const Gap(16),
                      DropdownButtonFormField<ProductSortOpton>(
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Theme.of(context).colorScheme.surface,
                          focusColor: Theme.of(context).colorScheme.surface,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                          ),
                        ),
                        icon: Icon(
                          Icons.keyboard_arrow_down,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                        value: cubit.sortOption,
                        hint: Text(
                          'Ordenar por',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        onChanged: (value) {
                          if (value == null) {
                            return;
                          }
                          _sortTable(value);
                        },
                        items: ProductSortOpton.values
                            .where(
                              (element) => element.tableColumnIndex != null,
                            )
                            .map(
                              (option) => DropdownMenuItem(
                                value: option,
                                child: Text(
                                  option.label,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      const Gap(16),
                      _FilterExpandableSection(
                        title: 'Segmentos',
                        children: cubit.categoriesSources
                            .map(
                              (category) => CheckboxListTile(
                                tileColor:
                                    Theme.of(context).colorScheme.surface,
                                dense: true,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                visualDensity: VisualDensity.compact,
                                title: Text(
                                  '${category.description} (${cubit.productFilters.firstWhere((element) => element.value == category).amount})',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                value: cubit.productFilters
                                    .firstWhere(
                                        (element) => element.value == category)
                                    .selected,
                                onChanged: (selected) {
                                  final item = cubit.productFilters
                                      .firstWhere(
                                        (element) => element.value == category,
                                      )
                                      .copyWith(selected: selected);
                                  cubit.toggleFilterV2(item);
                                  cubit.paginateProducts(
                                    products: displayedProducts,
                                  );
                                },
                              ),
                            )
                            .toList(),
                      ),
                      const Gap(16),
                      _FilterExpandableSection(
                        title: 'Categorias',
                        children: cubit.categories
                            .map(
                              (category) => CheckboxListTile(
                                tileColor:
                                    Theme.of(context).colorScheme.surface,
                                dense: true,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                visualDensity: VisualDensity.compact,
                                title: Text(
                                  '${category.description} (${cubit.productFilters.firstWhere((element) => element.value == category).amount})',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                value: cubit.productFilters
                                    .firstWhere(
                                        (element) => element.value == category)
                                    .selected,
                                onChanged: (selected) {
                                  final item = cubit.productFilters
                                      .firstWhere(
                                        (element) => element.value == category,
                                      )
                                      .copyWith(selected: selected);
                                  cubit.toggleFilterV2(item);
                                  cubit.paginateProducts(
                                    products: displayedProducts,
                                  );
                                },
                              ),
                            )
                            .toList(),
                      ),
                      const Gap(16),
                      _FilterExpandableSection(
                        title: 'Marcas',
                        children: cubit.brands
                            .map(
                              (brand) => CheckboxListTile(
                                tileColor:
                                    Theme.of(context).colorScheme.surface,
                                dense: true,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                visualDensity: VisualDensity.compact,
                                title: Text(
                                  '${brand.description} (${cubit.productFilters.firstWhere((element) => element.value == brand).amount})',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                value: cubit.productFilters
                                    .firstWhere(
                                        (element) => element.value == brand)
                                    .selected,
                                onChanged: (selected) {
                                  final item = cubit.productFilters
                                      .firstWhere(
                                        (element) => element.value == brand,
                                      )
                                      .copyWith(selected: selected);
                                  cubit.toggleFilterV2(item);
                                  cubit.paginateProducts(
                                    products: displayedProducts,
                                  );
                                },
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
                const Gap(16),
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (cubit.isValidExtraFilters()) ...[
                        FutureBuilder(
                          future: cubit.fetchCategoryOrBrand(
                            brandId: widget.currentQueryType == QueryType.brand
                                ? widget.redirectValue
                                : null,
                            categoryId:
                                widget.currentQueryType == QueryType.category
                                    ? widget.redirectValue
                                    : null,
                          ),
                          builder: (context, data) {
                            String title = '';
                            if (widget.currentQueryType ==
                                    QueryType.promotions ||
                                widget.currentQueryType ==
                                    QueryType.companyPromotions) {
                              title = 'Promoções';
                            } else {
                              if (data.connectionState ==
                                  ConnectionState.done) {
                                title = data.data?.$1?.description ??
                                    data.data?.$2?.description ??
                                    '';
                              }
                            }
                            return AnimatedOpacity(
                              duration: const Duration(milliseconds: 300),
                              opacity: (title.isNotEmpty || cubit.hasExtraInfo)
                                  ? 1
                                  : 0,
                              child: AutoSizeText(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.visible,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            );
                          },
                        )
                      ] else
                        SelectableText.rich(
                          TextSpan(
                            text: 'Resultados para:',
                            style: Theme.of(context).textTheme.headlineSmall,
                            children: [
                              TextSpan(
                                text: ' ${cubit.lastSearchedTerm}',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      SelectableText(
                        '${MaterialTheme.isCompactScreen(context) ? cubit.allPagedProductListings.length : cubit.filteredProductListings.length} produto(s)',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .secondaryContainer,
                            ),
                      ),
                      const Gap(16),
                      BaseCard(
                        child: Theme(
                          data: Theme.of(context).copyWith(
                            cardTheme: CardThemeData(
                              elevation: 0,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                            hoverColor: Theme.of(context)
                                .colorScheme
                                .secondaryContainer
                                .withOpacity(0.1),
                            iconTheme: IconThemeData(
                              opacity: 1,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            dataTableTheme: DataTableThemeData(
                              dataRowColor: WidgetStateProperty.all(
                                Theme.of(context).colorScheme.onPrimary,
                              ),
                            ),
                          ),
                          child: Localizations.override(
                            context: context,
                            locale: const Locale('pt', 'BR'),
                            child: PaginatedDataTable(
                              key: cubit.dataTableKey,
                              dataRowMinHeight: 60,
                              dataRowMaxHeight: 60,
                              horizontalMargin: 0,
                              columnSpacing: 0,
                              sortColumnIndex: cubit.sortColumnIndex,
                              sortAscending: cubit.sortAscending,
                              rowsPerPage: cubit.pageSize,
                              showCheckboxColumn: false,
                              columns: [
                                DataColumn(
                                    onSort: (columnIndex, ascending) {
                                      _sortTable(
                                        ProductSortOpton.values.firstWhere(
                                          (element) =>
                                              element.tableColumnIndex ==
                                              columnIndex,
                                        ),
                                      );
                                    },
                                    label: Text(
                                      'PRODUTO',
                                      style: _headerTextStyle,
                                    )),
                                const DataColumn(
                                  label: SizedBox.shrink(),
                                ),
                                DataColumn(
                                    label: Text(
                                  'REFERÊNCIA',
                                  style: _headerTextStyle,
                                )),
                                DataColumn(
                                  onSort: (columnIndex, ascending) {
                                    _sortTable(
                                      ProductSortOpton.values.firstWhere(
                                        (element) =>
                                            element.tableColumnIndex ==
                                            columnIndex,
                                      ),
                                    );
                                  },
                                  label: Text(
                                    'ESTOQUE',
                                    style: _headerTextStyle,
                                  ),
                                ),
                                DataColumn(
                                    label: Text(
                                  'PREÇO',
                                  style: _headerTextStyle,
                                )),
                                DataColumn(
                                    label: Text(
                                  'QUANTIDADE',
                                  style: _headerTextStyle,
                                )),
                                const DataColumn(label: SizedBox.shrink()),
                              ],
                              source: (state is SearchResultLoading &&
                                      state.isLoadingPrice)
                                  ? SearchResultDataTableSource(
                                      products: cubit.filteredProductListings,
                                      isLoadingPrice: true,
                                      context: context,
                                    )
                                  : productsTableSource,
                              showFirstLastButtons: true,
                              arrowHeadColor:
                                  Theme.of(context).colorScheme.primary,
                              onPageChanged: (value) {
                                _currentPage = (value / _pageSize).ceil();
                                log('Page changed to $_currentPage');

                                if (_currentPage == 0) {
                                  return;
                                }

                                cubit.paginateProducts(
                                  products: displayedProducts,
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FilterExpandableSection extends StatefulWidget {
  final List<Widget> children;
  final String title;

  const _FilterExpandableSection({
    required this.children,
    required this.title,
  });

  @override
  State<_FilterExpandableSection> createState() =>
      __FilterExpandableSectionState();
}

class __FilterExpandableSectionState extends State<_FilterExpandableSection> {
  @override
  Widget build(BuildContext context) {
    return BaseCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        initiallyExpanded: true,
        title: Text(
          widget.title,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        backgroundColor: Theme.of(context).colorScheme.outline,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        collapsedBackgroundColor: Theme.of(context).colorScheme.outline,
        iconColor: Theme.of(context).colorScheme.secondary,
        collapsedIconColor: Theme.of(context).colorScheme.secondary,
        children: widget.children,
      ),
    );
  }
}
