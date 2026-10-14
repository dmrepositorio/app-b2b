// Dart imports:

// Dart imports:
import 'dart:developer';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:bloc/bloc.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/princing_table/domain/usecases/get_pricing_table.dart';
import 'package:app_jspecas/modules/princing_table/domain/usecases/save_pricing_table.dart';
import 'package:app_jspecas/modules/region/domain/entities/region.dart';
import 'package:app_jspecas/modules/region/domain/usecases/get_cached_region.dart';
import 'package:app_jspecas/modules/region/domain/usecases/get_regions.dart';
import 'package:app_jspecas/modules/region/domain/usecases/save_region.dart';
import 'package:app_jspecas/modules/region/presentation/bloc/region_selector/region_selector_states.dart';

class RegionSelectorCubit extends Cubit<RegionSelectorState> {
  //Region
  late final GetRegions _getRegions;
  late final GetCachedRegion _getCachedRegion;
  late final SaveRegion _saveRegion;
  late Region? _selectedRegion;
  final List<Region> _regions = [];

  //Pricing Table
  late final GetPricingTable _getPricingTable;
  late final SavePricingTable _savePricingTable;

  late final ScrollController _scrollController;

  int maxResets = 3;
  int resetCount = 0;

  RegionSelectorCubit({
    required GetRegions getRegions,
    required SaveRegion saveRegion,
    required GetCachedRegion getCachedRegion,
    required GetPricingTable getPricingTable,
    required SavePricingTable savePricingTable,
    required ScrollController scrollController,
  }) : super(RegionSelectorInitial()) {
    _saveRegion = saveRegion;
    _getRegions = getRegions;
    _getCachedRegion = getCachedRegion;
    _getPricingTable = getPricingTable;
    _savePricingTable = savePricingTable;
    _scrollController = scrollController;
  }

  List<Region> get regions => _regions;
  Region? get selectedRegion => _selectedRegion;
  ScrollController get scrollController => _scrollController;

  @override
  Future<void> close() async {
    _scrollController.dispose();
    super.close();
  }

  void resetState() {
    emit(RegionSelectorInitial());
  }

  Future<void> selectRegion(Region region) async {
    _selectedRegion = region;
    _saveRegion(
      SaveRegionParams(region: region),
    );
    emit(
      RegionSelectorLoaded(
        regions: _regions,
        selectedRegion: region,
        loadingRegion: region,
      ),
    );
    await savePricingTable();
  }

  Future<void> savePricingTable() async {
    emit(RegionSelectorLoading());

    final result = await _getPricingTable(
      GetPricingTableParams(
          id: int.tryParse(_selectedRegion!.pricingTableId!) ?? 300),
    );

    result.fold(
      (failure) => emit(
        RegionSelectorError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
        ),
      ),
      (pricingTable) {
        _savePricingTable(
          SavePricingTableParams(pricingTable: pricingTable),
        );
        emit(
          RegionSelectorLoaded(
            regions: _regions,
            selectedRegion: _selectedRegion,
          ),
        );
      },
    );
  }

  Future<void> loadRegions({bool? autoSelect}) async {
    log('Called loadRegions');
    emit(RegionSelectorLoading());

    final result = await _getRegions(NoParams());

    result.fold(
      (failure) {
        emit(
          RegionSelectorError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (regions) {
        List<Region> filteredRegions = [];

        for (final region in regions) {
          if (!region.active) {
            continue;
          }
          if (region.name == null) {
            continue;
          }

          filteredRegions.add(region);
        }

        filteredRegions.sort(
            (a, b) => a.name!.toLowerCase().compareTo(b.name!.toLowerCase()));

        _regions.addAll(filteredRegions);
        emit(
          RegionSelectorLoaded(regions: filteredRegions),
        );
      },
    );

    if (result.isLeft()) {
      return;
    }

    if (autoSelect ?? false) {
      final cachedRegion = _getCachedRegion(NoParams()).fold(
        (failure) {
          return regions[0];
        },
        (cachedRegion) {
          return cachedRegion;
        },
      );

      await selectRegion(
        cachedRegion,
      );
    }
  }

  //TODO: this function parameter is only being used, because the appbar is always rebuilding
  //TODO: find a way to avoid this and remove the parameter
  Future<void> reset({bool manual = false}) async {
    if (resetCount >= maxResets && !manual) {
      emit(
        RegionSelectorError(
          title: 'Erro',
          message: 'Não foi possível carregar as regiões.',
        ),
      );
      return;
    }
    if (manual) {
      resetCount = 0;
    }
    resetCount++;
    _regions.clear();
    _selectedRegion = null;
    await loadRegions(autoSelect: true);
  }

  Future<void> animateToPreviousRegionItem({required int index}) async {
    double position = index * 46;
    await Future.delayed(const Duration(milliseconds: 500));

    _scrollController.animateTo(
      position,
      curve: Curves.linear,
      duration: const Duration(milliseconds: 500),
    );
  }
}
