// Dart imports:
import 'dart:developer';

// Flutter imports:
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_cubit.dart';
import 'package:app_jspecas/modules/vehicle/domain/entities/model_detail.dart';
import 'package:app_jspecas/modules/vehicle/domain/entities/vehicle_brand.dart';
import 'package:app_jspecas/modules/vehicle/domain/entities/vehicle_line.dart';
import 'package:app_jspecas/modules/vehicle/domain/entities/vehicle_name.dart';
import 'package:app_jspecas/modules/vehicle/domain/usecases/get_vehicle_brands.dart';
import 'package:app_jspecas/modules/vehicle/domain/usecases/get_vehicle_lines.dart';
import 'package:app_jspecas/modules/vehicle/domain/usecases/get_vehicle_models.dart';
import 'package:app_jspecas/modules/vehicle/domain/usecases/get_vehicle_names.dart';
import 'package:app_jspecas/modules/vehicle/domain/usecases/get_vehicle_years.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:bloc/bloc.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_state.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_search_history.dart';
import 'package:app_jspecas/modules/product/domain/usecases/retrieve_search_history.dart';
import 'package:app_jspecas/modules/product/domain/usecases/update_search_history.dart';

enum SearchFilterType {
  all,
  partNumber,
  id,
}

extension SearchFilterTypeExtension on SearchFilterType {
  String get name {
    switch (this) {
      case SearchFilterType.all:
        return 'Todos';
      case SearchFilterType.partNumber:
        return 'Part Number';
      case SearchFilterType.id:
        return 'Código';
      default:
        return 'Todos';
    }
  }

  String get value {
    switch (this) {
      case SearchFilterType.all:
        return 'all';
      case SearchFilterType.partNumber:
        return 'partNumber';
      case SearchFilterType.id:
        return 'id';
      default:
        return 'all';
    }
  }

  IconData get icon {
    switch (this) {
      case SearchFilterType.all:
        return Icons.search;
      case SearchFilterType.partNumber:
        return Icons.settings_applications_outlined;
      case SearchFilterType.id:
        return Icons.filter_1;
      default:
        return Icons.search;
    }
  }
}

enum VehicleField {
  line,
  brand,
  name,
  model,
  year,
}

class VehicleDTO {
  int? brandId;
  int? lineId;
  String? name;
  int? year;
  String? lineName;
  String? model;
  String? engine;
  String? configuration;
  String? brandName;

  bool get isNotEmpty =>
      brandId != null &&
      name != null &&
      year != null &&
      lineName != null &&
      model != null &&
      engine != null &&
      configuration != null &&
      brandName != null;

  bool get hasAnyValue =>
      brandId != null ||
      name != null ||
      year != null ||
      lineName != null ||
      model != null ||
      engine != null ||
      configuration != null ||
      brandName != null;

  bool get hasValidUrl =>
      brandId != null &&
      brandName != null &&
      name != null &&
      year != null &&
      model != null &&
      engine != null &&
      configuration != null;

  String get queryName => '$brandName $name $year';
  String? get urlName => !hasValidUrl
      ? null
      : '${brandName}_${brandId}_${name}_${year}_${model}_${engine}_$configuration';

  VehicleDTO({
    this.brandId,
    this.name,
    this.year,
    this.lineName,
    this.model,
    this.engine,
    this.configuration,
    this.brandName,
  });

  factory VehicleDTO.fromJson(Map<String, dynamic> json) {
    return VehicleDTO(
      brandId: json['brand_id'],
      name: json['name'],
      year: json['year'],
      lineName: json['line_name'],
      model: json['model'],
      engine: json['engine'],
      configuration: json['configuration'],
      brandName: json['brand_name'],
    );
  }

  factory VehicleDTO.fromUrl(String url) {
    final List<String> urlParts = url.split('_');
    return VehicleDTO(
      brandName: urlParts[0],
      brandId: int.parse(urlParts[1]),
      name: urlParts[2],
      year: int.parse(urlParts[3]),
      model: urlParts[4],
      engine: urlParts[5],
      configuration: urlParts[6],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'brand_id': brandId,
      'name': name,
      'year': year,
      'line_name': lineName,
      'model': model,
      'engine': engine,
      'configuration': configuration,
      'brand_name': brandName,
    };
  }

  @override
  String toString() {
    return 'VehicleDTO(brandId: $brandId, lineId: $lineId, name: $name, year: $year, lineName: $lineName, model: $model, engine: $engine, configuration: $configuration, brandName: $brandName)';
  }
}

class SearchBarCubit extends Cubit<SearchBarState> {
  late final TextEditingController _controller;
  late final FocusNode _searchBarFocusNode;
  late final OverlayPortalController _dropdownController;
  late final LayerLink _dropdownLink;

  late final RetrieveSearchHistory _retrieveSearchHistory;
  late final UpdateSearchHistory _updateSearchHistory;

  late final GetVehicleLines _getVehicleLines;
  late final GetVehicleBrands _getVehicleBrands;
  late final GetVehicleNames _getVehicleNames;
  late final GetVehicleModels _getVehicleModels;
  late final GetVehicleYears _getVehicleYears;

  late final TextEditingController _lineController;
  late final TextEditingController _brandController;
  late final TextEditingController _nameController;
  late final TextEditingController _modelController;
  late final TextEditingController _yearController;
  late final GlobalKey<FormState> _vehicleSearchFormKey;

  String? _initialQuery;
  double? _dropdownWidth;
  bool shouldRequestFocus = false;

  SearchProductListingType searchFilterType = SearchProductListingType.name;
  ProductSearchType productSearchType = ProductSearchType.all;

  List<SearchProductListingType> currentFilterOrder =
      List<SearchProductListingType>.from(SearchProductListingType.values);
  final List<ProductSearchHistory> _filteredSearchHistory = [];

  late final GlobalKey<AnimatedListState> _filterListKey;
  late final FocusNode _searchResultFocusNode;

  final int _maxSearchHistoryLength = 40;

  VehicleDTO vehicleDTO = VehicleDTO();
  List<VehicleLine>? vehicleLines;
  List<VehicleBrand>? vehicleBrands;
  List<VehicleName>? vehicleNames;
  List<ModelDetail>? vehicleModels;
  List<int>? vehicleYears;

  SearchBarCubit({
    required TextEditingController controller,
    required FocusNode animatedSearchBarFocusNode,
    required FocusNode webSearchBarFocusNode,
    required OverlayPortalController dropdownController,
    required LayerLink dropdownLink,
    required RetrieveSearchHistory retrieveSearchHistory,
    required UpdateSearchHistory updateSearchHistory,
    required GetVehicleLines getVehicleLines,
    required GetVehicleBrands getVehicleBrands,
    required GetVehicleNames getVehicleNames,
    required GetVehicleModels getVehicleModels,
    required GetVehicleYears getVehicleYears,
    required GlobalKey<AnimatedListState> listKey,
    required FocusNode searchResultFocusNode,
    required TextEditingController lineController,
    required TextEditingController brandController,
    required TextEditingController nameController,
    required TextEditingController modelController,
    required TextEditingController yearController,
    required GlobalKey<FormState> vehicleSearchFormKey,
  }) : super(SearchBarInitial()) {
    _controller = controller;
    _searchBarFocusNode = animatedSearchBarFocusNode;
    _dropdownController = dropdownController;
    _dropdownLink = dropdownLink;
    _retrieveSearchHistory = retrieveSearchHistory;
    _updateSearchHistory = updateSearchHistory;
    _getVehicleLines = getVehicleLines;
    _getVehicleBrands = getVehicleBrands;
    _getVehicleNames = getVehicleNames;
    _getVehicleModels = getVehicleModels;
    _getVehicleYears = getVehicleYears;
    _filterListKey = listKey;
    _searchResultFocusNode = searchResultFocusNode;
    _lineController = lineController;
    _brandController = brandController;
    _nameController = nameController;
    _modelController = modelController;
    _yearController = yearController;
    _vehicleSearchFormKey = vehicleSearchFormKey;
  }

  String? get initialQuery => _initialQuery;
  TextEditingController get controller => _controller;
  FocusNode get searchBarFocusNode => _searchBarFocusNode;
  FocusNode get webSearchBarFocusNode => _searchBarFocusNode;
  OverlayPortalController get dropdownController => _dropdownController;
  LayerLink get dropdownLink => _dropdownLink;
  double? get dropdownWidth => _dropdownWidth;

  GlobalKey<AnimatedListState> get listKey => _filterListKey;
  FocusNode get searchResultFocusNode => _searchResultFocusNode;

  TextEditingController get lineController => _lineController;
  TextEditingController get brandController => _brandController;
  TextEditingController get nameController => _nameController;
  TextEditingController get modelController => _modelController;
  TextEditingController get yearController => _yearController;

  GlobalKey<FormState> get vehicleSearchFormKey => _vehicleSearchFormKey;

  bool get hasVehicleDTO => vehicleDTO.isNotEmpty;
  bool get hasAnyVehicleDTO => vehicleDTO.hasAnyValue;

  List<ProductSearchHistory> get searchHistory {
    final List<ProductSearchHistory> localSearchHistory =
        _retrieveSearchHistory(NoParams()).getOrElse(() => null) ?? [];

    localSearchHistory.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return localSearchHistory;
  }

  List<ProductSearchHistory> get filteredSearchHistory =>
      _filteredSearchHistory.isEmpty ? searchHistory : _filteredSearchHistory;

  void onQueryChanged(String query) {
    log('onQueryChanged: $query');
    final filteredSearchHistory = searchHistory
        .where((historyItem) =>
            historyItem.product.toLowerCase().contains(query.toLowerCase()))
        .toList();

    _filteredSearchHistory.clear();
    _filteredSearchHistory.addAll(filteredSearchHistory);

    emit(
      SearchBarLoaded(
        initialQuery: initialQuery,
        searchHistory: filteredSearchHistory,
      ),
    );
  }

  bool validateQuery(String? query) {
    emit(SearchBarLoading());
    if (searchFilterType == SearchProductListingType.id &&
        query != null &&
        !RegExp(r'^[0-9]+$').hasMatch(query)) {
      emit(
        SearchBarError(
          title: 'Erro',
          message: 'O código deve conter apenas números.',
        ),
      );
      return false;
    }

    if (query == null || query.isEmpty) {
      emit(
        SearchBarError(
          title: 'Erro',
          message: 'O campo de busca não pode estar vazio.',
        ),
      );
      return false;
    }

    return true;
  }

  void setInitialQuery(String? query) {
    log('setInitialQuery: $query');

    _initialQuery = query;
    controller.text = query ?? '';

    // // Retrieve the current search history
    // final List<ProductSearchHistory> localSearchHistory =
    //     _retrieveSearchHistory(NoParams()).getOrElse(() => null) ?? [];

    // // Filter the search history based on the query
    // final filteredSearchHistory = localSearchHistory
    //     .where((historyItem) => historyItem.product
    //         .toLowerCase()
    //         .contains(query?.toLowerCase() ?? ''))
    //     .toList();

    // _filteredSearchHistory.clear();
    // _filteredSearchHistory.addAll(filteredSearchHistory);

    // // Emit a new state with the filtered search history
    emit(
      SearchBarLoaded(
        initialQuery: query,
        searchHistory: filteredSearchHistory,
      ),
    );
  }

  Future<void> addSearchHistory({
    required String query,
    ProductSearchType? type,
  }) async {
    if (query.isEmpty) {
      return;
    }

    final searchHistory =
        _retrieveSearchHistory(NoParams()).getOrElse(() => null);
    final newSearchHistory = ProductSearchHistory(
      product: query,
      searchType: type ?? productSearchType,
      createdAt: DateTime.now(),
      vehicleSpecs: hasVehicleDTO ? vehicleDTO : null,
    );

    if (searchHistory != null && searchHistory.isNotEmpty) {
      final updatedSearchHistory = [...searchHistory, newSearchHistory];
      updateHistory(productSearchHistory: updatedSearchHistory);
    } else {
      updateHistory(productSearchHistory: [newSearchHistory]);
    }
  }

  Future<void> removeSearchHistory({
    required ProductSearchHistory productSearchHistory,
  }) async {
    emit(SearchBarLoading());

    final searchHistory =
        _retrieveSearchHistory(NoParams()).getOrElse(() => null);

    if (searchHistory != null) {
      final updatedSearchHistory = searchHistory
          .where((element) => element.product != productSearchHistory.product)
          .toList();
      await updateHistory(productSearchHistory: updatedSearchHistory);
    }

    emit(
      SearchBarLoaded(
        initialQuery: initialQuery,
        searchHistory: searchHistory ?? [],
      ),
    );
  }

  Future<void> updateHistory({
    required List<ProductSearchHistory> productSearchHistory,
  }) async {
    final updateSearchHistoryResult = await _updateSearchHistory(
      UpdateSearchHistoryParams(
        productSearchHistory: _filterSearchHistory(
          productSearchHistoryToUpdate: productSearchHistory,
        ),
      ),
    );

    updateSearchHistoryResult.fold(
      (failure) {
        emit(
          SearchBarError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (success) {
        emit(
          SearchBarLoaded(
            initialQuery: initialQuery,
            searchHistory: searchHistory,
          ),
        );
      },
    );
  }

  void setSearchFilterType(SearchProductListingType filterType) {
    emit(SearchBarLoading());
    emit(SearchBarLoading());

    // Step 2: Update the mutable list instead of the constant enum values
    final newList = List<SearchProductListingType>.from(currentFilterOrder);
    newList.remove(filterType);
    newList.insert(0, filterType);
    currentFilterOrder = newList; // Update the mutable list

    searchFilterType =
        filterType; // Assuming this sets the currently active filter type

    // Step 3: Emit state with updated list order
    emit(
      SearchBarLoaded(
        initialQuery: initialQuery,
        searchHistory: searchHistory,
        // Optionally, include the currentFilterOrder if the UI needs to react to the order change
      ),
    );
  }

  void setProductSearchType(
    ProductSearchType searchType, {
    bool clear = false,
    VehicleDTO? vehicleDTO,
    bool initFields = true,
  }) {
    emit(SearchBarLoading());
    productSearchType = searchType;
    if (vehicleDTO != null && initFields) {
      _initVehicleDTO(vehicleSpecs: vehicleDTO);
    }
    if (searchFilterType != SearchProductListingType.name) {
      setSearchFilterType(SearchProductListingType.name);
    }
    if (clear) {
      _controller.clear();
    }
    emit(
      SearchBarLoaded(
        initialQuery: initialQuery,
        searchHistory: searchHistory,
      ),
    );
  }

  List<ProductSearchHistory> _filterSearchHistory({
    required List<ProductSearchHistory> productSearchHistoryToUpdate,
  }) {
    productSearchHistoryToUpdate.sort(
      (a, b) => a.createdAt.compareTo(b.createdAt),
    );

    final newSearchHistory =
        productSearchHistoryToUpdate.length > _maxSearchHistoryLength
            ? productSearchHistoryToUpdate.sublist(
                productSearchHistoryToUpdate.length - _maxSearchHistoryLength,
                productSearchHistoryToUpdate.length,
              )
            : productSearchHistoryToUpdate;

    for (var i = 0; i < newSearchHistory.length; i++) {
      for (var j = i + 1; j < newSearchHistory.length; j++) {
        if (newSearchHistory[i].product == newSearchHistory[j].product) {
          if (newSearchHistory[i]
              .createdAt
              .isBefore(newSearchHistory[j].createdAt)) {
            newSearchHistory.removeAt(i);
          } else {
            newSearchHistory.removeAt(j);
          }
        }
      }
    }

    return newSearchHistory;
  }

  void requestFocus() {
    shouldRequestFocus = true;
    emit(
      SearchBarLoaded(
        initialQuery: initialQuery,
        searchHistory: searchHistory,
      ),
    );
  }

  void setSearchTerm(String product) {
    _controller.text = product;
    emit(
      SearchBarLoaded(
        initialQuery: initialQuery,
        searchHistory: searchHistory,
      ),
    );
  }

  void resetHistory() {
    emit(SearchBarLoading());
    _filteredSearchHistory.clear();
    _filteredSearchHistory.addAll(searchHistory);
    emit(
      SearchBarLoaded(
        initialQuery: initialQuery,
        searchHistory: searchHistory,
      ),
    );
  }

  Future<List<String>> searchVehicleFieldOptions({
    required VehicleField field,
    String? query,
  }) async {
    emit(SearchBarLoading());

    final sanitizedQuery = query?.toLowerCase();

    switch (field) {
      case VehicleField.line:
        if (vehicleLines == null) {
          await _loadVehicleFieldData(field: field);
        }

        return (vehicleLines ?? [])
            .where((line) =>
                line.name.toLowerCase().contains(sanitizedQuery ?? ''))
            .map((line) => line.name)
            .toList();
      case VehicleField.brand:
        if (vehicleBrands == null) {
          await _loadVehicleFieldData(field: field);
        }

        return (vehicleBrands ?? [])
            .where((brand) =>
                brand.name.toLowerCase().contains(sanitizedQuery ?? ''))
            .map((brand) => brand.name)
            .toList();
      case VehicleField.name:
        if (vehicleNames == null) {
          await _loadVehicleFieldData(field: field);
        }

        return (vehicleNames ?? [])
            .where((name) =>
                (name.name ?? '').toLowerCase().contains(sanitizedQuery ?? ''))
            .map((name) => name.name ?? '')
            .toList();
      case VehicleField.model:
        if (vehicleModels == null) {
          await _loadVehicleFieldData(field: field);
        }

        return (vehicleModels ?? [])
            .where((model) => (model.model ?? '')
                .toLowerCase()
                .contains(sanitizedQuery ?? ''))
            .map((model) => (model.model ?? ''))
            .toList();
      case VehicleField.year:
        if (vehicleYears == null) {
          await _loadVehicleFieldData(field: field);
        }

        return (vehicleYears ?? []).map((year) => year.toString()).toList();

      default:
        return [];
    }
  }

  Future<void> _loadVehicleFieldData({
    required VehicleField field,
  }) async {
    switch (field) {
      case VehicleField.line:
        final vehicleLinesResult = await _getVehicleLines(NoParams());
        vehicleLinesResult.fold(
          (failure) {
            emit(
              SearchBarError(
                title: Helpers.mapFailureToTitle(failure),
                message: Helpers.mapFailureToMessage(failure),
              ),
            );
          },
          (lines) {
            vehicleLines ??= [];
            vehicleLines?.clear();
            vehicleLines?.addAll(lines);
            emit(
              SearchBarLoaded(
                initialQuery: initialQuery,
                searchHistory: searchHistory,
              ),
            );
          },
        );
        break;

      case VehicleField.brand:
        if (vehicleDTO.lineId == null) {
          break;
        }
        final vehicleBrandsResult = await _getVehicleBrands(
          GetVehicleBrandsParams(
            lineId: vehicleDTO.lineId!,
          ),
        );
        vehicleBrandsResult.fold(
          (failure) {
            emit(
              SearchBarError(
                title: Helpers.mapFailureToTitle(failure),
                message: Helpers.mapFailureToMessage(failure),
              ),
            );
          },
          (brands) {
            vehicleBrands ??= [];
            vehicleBrands?.clear();
            vehicleBrands?.addAll(brands);
            emit(
              SearchBarLoaded(
                initialQuery: initialQuery,
                searchHistory: searchHistory,
              ),
            );
          },
        );
        break;

      case VehicleField.name:
        if (vehicleDTO.brandId == null) {
          break;
        }
        final vehicleNamesResult = await _getVehicleNames(
          GetVehicleNamesParams(
            brandId: vehicleDTO.brandId!,
          ),
        );
        vehicleNamesResult.fold(
          (failure) {
            emit(
              SearchBarError(
                title: Helpers.mapFailureToTitle(failure),
                message: Helpers.mapFailureToMessage(failure),
              ),
            );
          },
          (names) {
            vehicleNames ??= [];

            vehicleNames?.clear();
            vehicleNames?.addAll(names);
            emit(
              SearchBarLoaded(
                initialQuery: initialQuery,
                searchHistory: searchHistory,
              ),
            );
          },
        );
        break;

      case VehicleField.model:
        if (vehicleDTO.name == null || vehicleDTO.brandId == null) {
          break;
        }
        final vehicleModelsResult = await _getVehicleModels(
          GetVehicleModelsParams(
            name: vehicleDTO.name!,
            brandId: vehicleDTO.brandId!,
          ),
        );
        vehicleModelsResult.fold(
          (failure) {
            emit(
              SearchBarError(
                title: Helpers.mapFailureToTitle(failure),
                message: Helpers.mapFailureToMessage(failure),
              ),
            );
          },
          (models) {
            vehicleModels ??= [];

            vehicleModels?.clear();
            vehicleModels?.addAll(models);
            emit(
              SearchBarLoaded(
                initialQuery: initialQuery,
                searchHistory: searchHistory,
              ),
            );
          },
        );
        break;

      case VehicleField.year:
        if (vehicleDTO.model == null ||
            vehicleDTO.name == null ||
            vehicleDTO.brandId == null ||
            vehicleDTO.configuration == null ||
            vehicleDTO.engine == null) {
          break;
        }
        final vehicleYearsResult = await _getVehicleYears(
          GetVehicleYearsParams(
            brandId: vehicleDTO.brandId!,
            model: vehicleDTO.model!,
            name: vehicleDTO.name!,
            configuration: vehicleDTO.configuration!,
            engine: vehicleDTO.engine!,
          ),
        );
        vehicleYearsResult.fold(
          (failure) {
            emit(
              SearchBarError(
                title: Helpers.mapFailureToTitle(failure),
                message: Helpers.mapFailureToMessage(failure),
              ),
            );
          },
          (years) {
            vehicleYears ??= [];

            vehicleYears?.clear();
            vehicleYears?.addAll(years);
            emit(
              SearchBarLoaded(
                initialQuery: initialQuery,
                searchHistory: searchHistory,
              ),
            );
          },
        );
        break;
      default:
        break;
    }
  }

  void setVehicleField({
    required VehicleField field,
    required String value,
  }) {
    emit(SearchBarLoading());
    _updateRemainingFields(field: field);
    switch (field) {
      case VehicleField.line:
        if (vehicleLines == null) {
          break;
        }
        vehicleDTO.lineId =
            vehicleLines!.firstWhere((line) => line.name == value).id;
        vehicleDTO.lineName = value;
        _lineController.text = value;
        break;
      case VehicleField.brand:
        if (vehicleBrands == null) {
          break;
        }
        vehicleDTO.brandId =
            vehicleBrands!.firstWhere((brand) => brand.name == value).id;
        vehicleDTO.brandName = value;
        _brandController.text = value;
        break;
      case VehicleField.name:
        if (vehicleNames == null) {
          break;
        }
        vehicleDTO.name =
            vehicleNames!.firstWhere((name) => name.name == value).name;
        _nameController.text = value;
        break;
      case VehicleField.model:
        if (vehicleModels == null) {
          break;
        }
        final model =
            vehicleModels!.firstWhere((model) => model.model == value);
        vehicleDTO.model = model.model;
        vehicleDTO.configuration = model.configuration;
        vehicleDTO.engine = model.engine;
        _modelController.text = value;
        break;
      case VehicleField.year:
        vehicleDTO.year = int.parse(value);
        _yearController.text = value;
        break;

      default:
        break;
    }
    emit(
      SearchBarLoaded(
        initialQuery: initialQuery,
        searchHistory: searchHistory,
      ),
    );
  }

  void _updateRemainingFields({required VehicleField field}) {
    emit(SearchBarLoading());
    switch (field) {
      case VehicleField.line:
        vehicleDTO.brandId = null;
        vehicleDTO.name = null;
        vehicleDTO.model = null;
        vehicleDTO.year = null;
        vehicleDTO.brandName = null;
        vehicleDTO.lineName = null;

        _brandController.clear();
        _nameController.clear();
        _modelController.clear();
        _yearController.clear();

        vehicleBrands = null;
        vehicleNames = null;
        vehicleModels = null;
        vehicleYears = null;
        break;
      case VehicleField.brand:
        vehicleDTO.name = null;
        vehicleDTO.model = null;
        vehicleDTO.year = null;

        _nameController.clear();
        _modelController.clear();
        _yearController.clear();

        vehicleNames = null;
        vehicleModels = null;
        vehicleYears = null;
        break;
      case VehicleField.name:
        vehicleDTO.model = null;
        vehicleDTO.year = null;

        _modelController.clear();
        _yearController.clear();

        vehicleModels = null;
        vehicleYears = null;
        break;
      case VehicleField.model:
        vehicleDTO.year = null;

        _yearController.clear();

        vehicleYears = null;
        break;
      case VehicleField.year:
        break;
      default:
        break;
    }
    emit(
      SearchBarLoaded(
        initialQuery: initialQuery,
        searchHistory: searchHistory,
      ),
    );
  }

  void _initVehicleDTO({required VehicleDTO vehicleSpecs}) {
    vehicleDTO = vehicleSpecs;
    _lineController.text = vehicleSpecs.lineName ?? '';
    _brandController.text = vehicleSpecs.brandName ?? '';
    _nameController.text = vehicleSpecs.name ?? '';
    _modelController.text = vehicleSpecs.model ?? '';
    _yearController.text = vehicleSpecs.year?.toString() ?? '';
  }

  void clearVehicleDTO() {
    emit(SearchBarLoading());
    vehicleDTO = VehicleDTO();
    _lineController.clear();
    _brandController.clear();
    _nameController.clear();
    _modelController.clear();
    _yearController.clear();
    vehicleLines = null;
    vehicleBrands = null;
    vehicleNames = null;
    vehicleModels = null;
    vehicleYears = null;
    emit(
      SearchBarLoaded(
        initialQuery: initialQuery,
        searchHistory: searchHistory,
      ),
    );
  }
}
