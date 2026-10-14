import 'dart:async';

import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_state.dart';
import 'package:app_jspecas/core/presentation/widgets/search_bar/license_plate.dart';
import 'package:app_jspecas/core/routes/app_router.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:jslabs_theme/widgets/primitives/base_text_form_field.dart';

class ProductSearchTypeTabs extends StatefulWidget {
  final bool? isValidLicensePlate;
  final MenuController? menuController;
  const ProductSearchTypeTabs({
    super.key,
    this.isValidLicensePlate,
    this.menuController,
  });

  @override
  State<ProductSearchTypeTabs> createState() => _ProductSearchTypeTabsState();
}

class _ProductSearchTypeTabsState extends State<ProductSearchTypeTabs>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final SearchBarCubit cubit;

  double? get tabViewHeight {
    switch (_tabController.index) {
      case 0:
        return !MaterialTheme.isCompactScreen(context) ? 90 : 160;
      case 1:
        return !MaterialTheme.isCompactScreen(context) ? 110 : 130;
      case 2:
        return !MaterialTheme.isCompactScreen(context) ? 330 : 400;
      default:
        return 150;
    }
  }

  @override
  void initState() {
    cubit = context.read<SearchBarCubit>();
    _tabController = TabController(
      length: ProductSearchType.values.length,
      initialIndex: ProductSearchType.values.indexOf(cubit.productSearchType),
      vsync: this,
    );

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchBarCubit, SearchBarState>(
      builder: (context, state) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TabBar(
              controller: _tabController,
              padding: const EdgeInsets.all(0),
              labelPadding: const EdgeInsets.all(0),
              indicatorPadding: const EdgeInsets.all(0),
              indicatorSize: TabBarIndicatorSize.label,
              indicator: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Theme.of(context).colorScheme.primary,
                    width: 2,
                  ),
                ),
              ),
              onTap: (index) {
                setState(() {});
                cubit.controller.clear();
                cubit.setProductSearchType(ProductSearchType.values[index]);
              },
              tabs: ProductSearchType.values
                  .map(
                    (type) => Tab(
                      text: type.label,
                      icon: Icon(type.icon),
                    ),
                  )
                  .toList(),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: tabViewHeight,
              width: !MaterialTheme.isCompactScreen(context)
                  ? Helpers.getSearchBarWidth(context)
                  : null,
              padding: MaterialTheme.isCompactScreen(context)
                  ? const EdgeInsets.symmetric(horizontal: 22)
                  : null,
              child: TabBarView(
                controller: _tabController,
                physics: const NeverScrollableScrollPhysics(),

                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Gap(16),
                      Text(
                        'Filtros',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const Gap(16),
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.start,
                          children: SearchProductListingType.values
                              .map(
                                (type) => GestureDetector(
                                  onTap: () {
                                    cubit.setSearchFilterType(type);
                                  },
                                  child: FilterChip(
                                    selected: cubit.searchFilterType == type,
                                    label: Text(type.label),
                                    onSelected: (isSelected) {
                                      cubit.setSearchFilterType(type);
                                    },
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: !MaterialTheme.isCompactScreen(context)
                        ? const EdgeInsets.symmetric(horizontal: 80)
                        : const EdgeInsets.all(0),
                    child: LicensePlate(
                      width: !MaterialTheme.isCompactScreen(context)
                          ? Helpers.getSearchBarWidth(context) * 0.6
                          : MediaQuery.sizeOf(context).width,
                      controller: cubit.controller,
                      onSubmitted: (value) {
                        if (!(widget.isValidLicensePlate ?? false)) return;
                        final searchResultCubit =
                            context.read<SearchResultCubit>();
                        cubit.setProductSearchType(
                          ProductSearchType.licensePlate,
                        );

                        if (MaterialTheme.isCompactScreen(context)) {
                          searchResultCubit.searchProductsByLicensePlate(
                            licensePlate: value,
                          );
                        }

                        while (context.canPop()) {
                          context.pop();
                        }

                        widget.menuController?.close();

                        if (MaterialTheme.isCompactScreen(context)) {
                          context.pushNamed(
                            AppRoutes.productSearch.name,
                            queryParameters: {'query': value},
                          );
                        } else {
                          GoRouter.of(context).pushRoute(
                            AppRoutes.productSearch,
                            queryParameters: {
                              'tipo_produto': cubit.productSearchType.value,
                              'tipo_filtro': cubit.searchFilterType.value,
                              'tipo_busca': QueryType.query.value,
                              'termo': value,
                            },
                          );
                        }
                      },
                    ),
                  ),
                  Column(
                    children: [
                      Form(
                        key: cubit.vehicleSearchFormKey,
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              const Gap(16),
                              Row(
                                children: [
                                  Expanded(
                                    child: _AutocompleteFormField(
                                      labelText: 'Classificação',
                                      hintText: 'Ex: Caminhões',
                                      controller: cubit.lineController,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Campo obrigatório';
                                        }
                                        return null;
                                      },
                                      onSelected: (value) {
                                        cubit.setVehicleField(
                                          field: VehicleField.line,
                                          value: value.toString(),
                                        );
                                        if (widget.menuController != null) {
                                          WidgetsBinding.instance
                                              .addPostFrameCallback((_) {
                                            widget.menuController!.close();
                                            widget.menuController!.open();
                                          });
                                        }
                                      },
                                      optionsBuilder: (value) async {
                                        final options = await cubit
                                            .searchVehicleFieldOptions(
                                          field: VehicleField.line,
                                          query: value,
                                        );
                                        return options;
                                      },
                                    ),
                                  ),
                                  const Gap(16),
                                  Expanded(
                                    child: _AutocompleteFormField(
                                      labelText: 'Marca',
                                      hintText: 'Ex: Volvo',
                                      controller: cubit.brandController,
                                      enabled: cubit.vehicleDTO.lineId != null,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Campo obrigatório';
                                        }
                                        if (cubit.vehicleDTO.lineId == null) {
                                          return 'Selecione a classificação';
                                        }
                                        return null;
                                      },
                                      onSelected: (option) {
                                        cubit.setVehicleField(
                                          field: VehicleField.brand,
                                          value: option,
                                        );
                                        if (widget.menuController != null) {
                                          WidgetsBinding.instance
                                              .addPostFrameCallback((_) {
                                            widget.menuController!.close();
                                            widget.menuController!.open();
                                          });
                                        }
                                      },
                                      optionsBuilder: (value) async {
                                        final options = await cubit
                                            .searchVehicleFieldOptions(
                                          field: VehicleField.brand,
                                          query: value,
                                        );
                                        return options;
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const Gap(16),
                              _AutocompleteFormField(
                                labelText: 'Nome',
                                hintText: 'Digite o nome do veículo',
                                controller: cubit.nameController,
                                enabled: cubit.vehicleDTO.brandId != null,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Campo obrigatório';
                                  }
                                  if (cubit.vehicleDTO.brandId == null) {
                                    return 'Selecione a marca';
                                  }
                                  return null;
                                },
                                onSelected: (option) {
                                  cubit.setVehicleField(
                                    field: VehicleField.name,
                                    value: option,
                                  );
                                  if (widget.menuController != null) {
                                    WidgetsBinding.instance
                                        .addPostFrameCallback((_) {
                                      widget.menuController!.close();
                                      widget.menuController!.open();
                                    });
                                  }
                                },
                                optionsBuilder: (value) async {
                                  final options =
                                      await cubit.searchVehicleFieldOptions(
                                    field: VehicleField.name,
                                    query: value,
                                  );
                                  return options;
                                },
                              ),
                              const Gap(16),
                              Row(
                                children: [
                                  Expanded(
                                    child: _AutocompleteFormField(
                                      labelText: 'Modelo',
                                      hintText: 'Ex: FH',
                                      controller: cubit.modelController,
                                      enabled: cubit.vehicleDTO.name != null &&
                                          cubit.vehicleDTO.brandId != null,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Campo obrigatório';
                                        }
                                        if (cubit.vehicleDTO.brandId == null) {
                                          return 'Selecione a marca';
                                        }
                                        if (cubit.vehicleDTO.name == null) {
                                          return 'Selecione o nome';
                                        }
                                        return null;
                                      },
                                      onSelected: (option) {
                                        cubit.setVehicleField(
                                          field: VehicleField.model,
                                          value: option,
                                        );
                                        if (widget.menuController != null) {
                                          WidgetsBinding.instance
                                              .addPostFrameCallback((_) {
                                            widget.menuController!.close();
                                            widget.menuController!.open();
                                          });
                                        }
                                      },
                                      optionsBuilder: (value) async {
                                        final options = await cubit
                                            .searchVehicleFieldOptions(
                                          field: VehicleField.model,
                                          query: value,
                                        );

                                        return options;
                                      },
                                    ),
                                  ),
                                  const Gap(16),
                                  Expanded(
                                    child: _AutocompleteFormField(
                                      labelText: 'Ano',
                                      hintText: 'Ex: 2021',
                                      controller: cubit.yearController,
                                      enabled:
                                          cubit.vehicleDTO.brandId != null &&
                                              cubit.vehicleDTO.name != null &&
                                              cubit.vehicleDTO.model != null &&
                                              cubit.vehicleDTO.engine != null &&
                                              cubit.vehicleDTO.configuration !=
                                                  null,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Campo obrigatório';
                                        }
                                        if (cubit.vehicleDTO.brandId == null) {
                                          return 'Selecione a marca';
                                        }
                                        if (cubit.vehicleDTO.name == null) {
                                          return 'Selecione o nome';
                                        }
                                        if (cubit.vehicleDTO.model == null) {
                                          return 'Selecione o modelo';
                                        }
                                        if (cubit.vehicleDTO.engine == null) {
                                          return 'Selecione o modelo';
                                        }
                                        if (cubit.vehicleDTO.configuration ==
                                            null) {
                                          return 'Selecione a modelo';
                                        }
                                        return null;
                                      },
                                      onSelected: (option) {
                                        cubit.setVehicleField(
                                          field: VehicleField.year,
                                          value: option,
                                        );
                                        if (widget.menuController != null) {
                                          WidgetsBinding.instance
                                              .addPostFrameCallback((_) {
                                            widget.menuController!.close();
                                            widget.menuController!.open();
                                          });
                                        }
                                      },
                                      optionsBuilder: (value) async {
                                        final options = await cubit
                                            .searchVehicleFieldOptions(
                                          field: VehicleField.year,
                                          query: value,
                                        );
                                        return options;
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Gap(16),
                      Row(
                        children: [
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 300),
                            opacity: cubit.hasAnyVehicleDTO ? 1 : 0,
                            child: TextButton(
                              onPressed: () {
                                cubit.clearVehicleDTO();
                              },
                              child: const Text('Limpar campos'),
                            ),
                          ),
                          const Spacer(),
                          FilledButton.icon(
                            icon: const Icon(Icons.search),
                            label: const Text('Buscar'),
                            onPressed: cubit.hasVehicleDTO
                                ? () {
                                    if (cubit.vehicleSearchFormKey.currentState!
                                        .validate()) {
                                      while (context.canPop()) {
                                        context.pop();
                                      }

                                      if (!MaterialTheme.isCompactScreen(
                                          context)) {
                                        cubit.setProductSearchType(
                                          ProductSearchType.vehicle,
                                          vehicleDTO: cubit.vehicleDTO,
                                        );
                                        GoRouter.of(context).pushRoute(
                                          AppRoutes.productSearch,
                                          queryParameters: {
                                            'tipo_produto':
                                                cubit.productSearchType.value,
                                            'tipo_filtro':
                                                cubit.searchFilterType.value,
                                            'tipo_busca': QueryType.query.value,
                                            'termo': cubit.vehicleDTO.urlName,
                                          },
                                        );
                                        widget.menuController?.close();
                                      } else {
                                        context
                                            .read<SearchResultCubit>()
                                            .searchProductsByVehicle();
                                        context.pushNamed(
                                          AppRoutes.productSearch.name,
                                          queryParameters: {
                                            'query': cubit.vehicleDTO.queryName,
                                          },
                                        );
                                      }
                                    }
                                  }
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],

                // children: ProductSearchType.values
                //     .map(
                //       (type) => Container(
                //         color: Colors.primaries[
                //             ProductSearchType.values.indexOf(type) %
                //                 Colors.primaries.length],
                //       ),
                //     )
                //     .toList(),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ignore: must_be_immutable
class _AutocompleteFormField extends StatefulWidget {
  final String? labelText;
  final String? hintText;
  // FutureOr<Iterable<String>> Function(TextEditingValue search) optionsBuilder;
  FutureOr<List<dynamic>?> Function(String search) optionsBuilder;
  final void Function(String) onSelected;
  final bool enabled;
  final TextEditingController? controller;
  String? Function(String? value)? validator;

  _AutocompleteFormField({
    this.labelText,
    this.hintText,
    required this.optionsBuilder,
    required this.onSelected,
    this.enabled = true,
    this.controller,
    this.validator,
  });

  @override
  State<_AutocompleteFormField> createState() => __AutocompleteFormFieldState();
}

class __AutocompleteFormFieldState extends State<_AutocompleteFormField> {
  late final TextEditingController _controller;
  late final SuggestionsController _suggestionsController;
  late final FocusNode _focusNode;
  @override
  void initState() {
    _controller = widget.controller ?? TextEditingController();
    _focusNode = FocusNode();
    _suggestionsController = SuggestionsController();

    _focusNode.addListener(() {});

    super.initState();
  }

  @override
  void didUpdateWidget(covariant _AutocompleteFormField oldWidget) {
    if (oldWidget.optionsBuilder != widget.optionsBuilder) {
      _suggestionsController.refresh();
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    return TypeAheadField(
      controller: _controller,
      focusNode: _focusNode,
      suggestionsController: _suggestionsController,
      hideOnSelect: false,
      debounceDuration: const Duration(milliseconds: 10),
      errorBuilder: (context, error) {
        return ListTile(
          title: Text(
            error.toString(),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        );
      },
      itemBuilder: (context, option) {
        return Listener(
          onPointerDown: (_) {
            widget.onSelected(option);
            _suggestionsController.refresh();
          },
          child: ListTile(
            title: Text(option.toString()),
          ),
        );
      },
      onSelected: (option) {
        widget.onSelected(option);
        _suggestionsController.refresh();
      },
      suggestionsCallback: (value) async {
        return widget.optionsBuilder(value);
      },
      emptyBuilder: (context) {
        return ListTile(
          title: Text(
            'Nenhum resultado encontrado',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        );
      },
      builder: (context, controller, focusNode) {
        return BaseTextFormField(
          controller: controller,
          focusNode: focusNode,
          enabled: widget.enabled,
          labelText: widget.labelText,
          hintText: widget.hintText,
          validator: widget.validator,
          style: Theme.of(context).textTheme.bodySmall,
          minLines: 1,
          maxLines: 1,
          hintStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              ),
          decoration: BaseTextFormFieldDecorationType.outlined,
        );
      },
    );
    // return Autocomplete<String>(
    //   optionsBuilder: widget.optionsBuilder,
    //   onSelected: (option) {
    //     widget.onSelected(option);
    //   },
    //   initialValue: TextEditingValue(text: _controller.text),
    //   fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
    //     return BaseTextFormField(
    //       controller: controller,
    //       focusNode: focusNode,
    //       labelText: widget.labelText,
    //       hintText: widget.hintText,
    //       enabled: widget.enabled,
    //       readOnly: !widget.enabled,
    //       style: Theme.of(context).textTheme.bodySmall,
    //       minLines: 1,
    //       maxLines: 1,
    //       onFieldSubmitted: (value) {
    //         onFieldSubmitted();
    //       },
    //       hintStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
    //             color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
    //           ),
    //       decoration: BaseTextFormFieldDecorationType.outlined,
    //     );
    //   },
    // );
  }
}
