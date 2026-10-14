import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:jslabs_theme/jslabs_theme.dart';

enum SpecificFilterType {
  brand,
  category,
  categorySouce;
}

class ProductFilterItem<T> {
  final T value;
  final int amount;
  final bool selected;
  final SpecificFilterType specificFilterType;

  ProductFilterItem({
    required this.value,
    required this.amount,
    required this.selected,
    required this.specificFilterType,
  });

  ProductFilterItem<T> copyWith({
    T? value,
    int? amount,
    bool? selected,
    SpecificFilterType? specificFilterType,
  }) {
    return ProductFilterItem(
      value: value ?? this.value,
      amount: amount ?? this.amount,
      selected: selected ?? this.selected,
      specificFilterType: specificFilterType ?? this.specificFilterType,
    );
  }
}

class ProductFilterModal extends StatefulWidget {
  final Function(
    String? search,
  )? onSearch;
  final Function(
    ProductFilterItem item,
  )? onFilterItemTap;

  const ProductFilterModal({
    super.key,
    this.onSearch,
    this.onFilterItemTap,
  });

  @override
  State<ProductFilterModal> createState() => _ProductFilterModalState();

  static Future<void> show(
    BuildContext context, {
    Function(
      ProductFilterItem item,
    )? onFilterItemTap,
    Function(
      String? search,
    )? onSearch,
  }) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return ProductFilterModal(
          onFilterItemTap: onFilterItemTap,
          onSearch: onSearch,
        );
      },
    );
  }
}

class _ProductFilterModalState extends State<ProductFilterModal> {
  late final SearchResultCubit cubit;
  late final TextEditingController _searchController;

  @override
  initState() {
    cubit = context.read<SearchResultCubit>();
    _searchController = TextEditingController();
    _searchController.text = cubit.filterTerm ?? '';
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchResultCubit, SearchResultState>(
      builder: (context, state) {
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.6,
          ),
          child: BaseModalBottomSheet(
            icon: Icons.filter_alt_outlined,
            trailing: GestureDetector(
              onTap: () {
                cubit.clearFilters();
                if (widget.onSearch != null) {
                  widget.onSearch!(null);
                }
                Navigator.of(context).pop();
              },
              child: Padding(
                padding: const EdgeInsets.only(
                  right: 16,
                  top: 2,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.close,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    Text(
                      'Limpar',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            title: 'Filtrar',
            child: Column(
              children: [
                SearchBar(
                  controller: _searchController,
                  hintText: 'Filtrar por palavra-chave',
                  backgroundColor: WidgetStatePropertyAll(
                    Theme.of(context).colorScheme.outline,
                  ),
                  elevation: const WidgetStatePropertyAll(0),
                  onChanged: (value) {
                    if (value.isEmpty) {
                      cubit.setFilterTerm(null);
                    }
                    cubit.setFilterTerm(value);
                  },
                  onSubmitted: (value) {
                    cubit.setFilterTerm(value);
                  },
                  trailing: [
                    Icon(
                      Icons.search,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    const Gap(8),
                  ],
                ),
                const Gap(16),
                SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _FilterExpandableSection(
                        title: 'SEGMENTOS',
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: cubit.categoriesSources
                              .map(
                                (category) => FilterChip(
                                  onSelected: (selected) {
                                    final item = cubit.productFilters
                                        .firstWhere(
                                          (element) =>
                                              element.value == category,
                                        )
                                        .copyWith(selected: selected);
                                    if (widget.onFilterItemTap != null) {
                                      widget.onFilterItemTap!(item);
                                    }
                                    cubit.toggleFilter(item);
                                  },
                                  selected: cubit.productFilters
                                      .firstWhere((element) =>
                                          element.value == category)
                                      .selected,
                                  label: Text(
                                    '${category.description} (${cubit.productFilters.firstWhere((element) => element.value == category).amount})',
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const Gap(16),
                      _FilterExpandableSection(
                        title: 'CATEGORIAS',
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: cubit.categories
                              .map(
                                (category) => FilterChip(
                                  onSelected: (selected) {
                                    final item = cubit.productFilters
                                        .firstWhere(
                                          (element) =>
                                              element.value == category,
                                        )
                                        .copyWith(selected: selected);
                                    if (widget.onFilterItemTap != null) {
                                      widget.onFilterItemTap!(item);
                                    }
                                    cubit.toggleFilter(item);
                                  },
                                  selected: cubit.productFilters
                                      .firstWhere((element) =>
                                          element.value == category)
                                      .selected,
                                  label: Text(
                                    '${category.description} (${cubit.productFilters.firstWhere((element) => element.value == category).amount})',
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const Gap(16),
                      _FilterExpandableSection(
                        title: 'MARCAS',
                        child: Wrap(
                          spacing: 8,
                          children: cubit.brands
                              .map(
                                (brand) => FilterChip(
                                  onSelected: (selected) {
                                    final item = cubit.productFilters
                                        .firstWhere(
                                          (element) => element.value == brand,
                                        )
                                        .copyWith(selected: selected);
                                    if (widget.onFilterItemTap != null) {
                                      widget.onFilterItemTap!(item);
                                    }
                                    cubit.toggleFilter(item);
                                  },
                                  selected: cubit.productFilters
                                      .firstWhere(
                                          (element) => element.value == brand)
                                      .selected,
                                  label: Text(
                                    '${brand.description} (${cubit.productFilters.firstWhere((element) => element.value == brand).amount})',
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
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

class _FilterExpandableSection extends StatefulWidget {
  final String title;
  final Widget child;

  const _FilterExpandableSection({
    required this.title,
    required this.child,
  });

  @override
  State<_FilterExpandableSection> createState() =>
      __FilterExpandableSectionState();
}

class __FilterExpandableSectionState extends State<_FilterExpandableSection> {
  bool _expanded = true;

  void _toggleExpanded() {
    setState(() {
      _expanded = !_expanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          title: Text(
            widget.title,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color:
                      Theme.of(context).colorScheme.secondary.withOpacity(0.7),
                  letterSpacing: 1.8,
                ),
          ),
          contentPadding: const EdgeInsets.all(0),
          onTap: _toggleExpanded,
          trailing: IconButton(
            icon: Icon(
              _expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
            ),
            onPressed: _toggleExpanded,
          ),
        ),
        const Gap(8),
        AnimatedCrossFade(
          layoutBuilder: (topChild, topChildKey, bottomChild, bottomChildKey) =>
              topChild,
          firstChild: const SizedBox.shrink(),
          secondChild: widget.child,
          crossFadeState:
              _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 300),
        ),
      ],
    );
  }
}
