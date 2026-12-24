// Dart imports:
import 'dart:developer';

// Flutter imports:
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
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

class SearchBarCubit extends Cubit<SearchBarState> {
  late final TextEditingController _controller;
  late final FocusNode _searchBarFocusNode;
  late final OverlayPortalController _dropdownController;
  late final LayerLink _dropdownLink;

  late final RetrieveSearchHistory _retrieveSearchHistory;
  late final UpdateSearchHistory _updateSearchHistory;

  String? _initialQuery;
  double? _dropdownWidth;
  bool shouldRequestFocus = false;

  SearchProductListingType searchFilterType = SearchProductListingType.name;

  List<SearchProductListingType> currentFilterOrder =
      List<SearchProductListingType>.from(SearchProductListingType.values);
  final List<ProductSearchHistory> _filteredSearchHistory = [];

  late final GlobalKey<AnimatedListState> _filterListKey;
  late final FocusNode _searchResultFocusNode;

  final int _maxSearchHistoryLength = 40;

  SearchBarCubit({
    required TextEditingController controller,
    required FocusNode animatedSearchBarFocusNode,
    required FocusNode webSearchBarFocusNode,
    required OverlayPortalController dropdownController,
    required LayerLink dropdownLink,
    required RetrieveSearchHistory retrieveSearchHistory,
    required UpdateSearchHistory updateSearchHistory,
    required GlobalKey<AnimatedListState> listKey,
    required FocusNode searchResultFocusNode,
  }) : super(SearchBarInitial()) {
    _controller = controller;
    _searchBarFocusNode = animatedSearchBarFocusNode;
    _dropdownController = dropdownController;
    _dropdownLink = dropdownLink;
    _retrieveSearchHistory = retrieveSearchHistory;
    _updateSearchHistory = updateSearchHistory;
    _filterListKey = listKey;
    _searchResultFocusNode = searchResultFocusNode;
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
  }) async {
    if (query.isEmpty) {
      return;
    }

    final searchHistory =
        _retrieveSearchHistory(NoParams()).getOrElse(() => null);
    final newSearchHistory = ProductSearchHistory(
      product: query,
      createdAt: DateTime.now(),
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
}
