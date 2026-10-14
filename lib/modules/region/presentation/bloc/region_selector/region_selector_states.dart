// Dart imports:

// Package imports:
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/region/domain/entities/region.dart';

abstract class RegionSelectorState extends Equatable {}

class RegionSelectorInitial extends RegionSelectorState {
  @override
  List<Object> get props => [];
}

class RegionSelectorLoading extends RegionSelectorState {
  @override
  List<Object> get props => [];
}

class RegionSelectorLoaded extends RegionSelectorState {
  final List<Region> regions;
  //TODO: verify if this attribute needs to be nullable
  final Region? selectedRegion;
  final Region? loadingRegion;

  RegionSelectorLoaded({
    required this.regions,
    this.selectedRegion,
    this.loadingRegion,
  });

  @override
  List<Object> get props => [regions, selectedRegion ?? ''];
}

class RegionSelectorError extends RegionSelectorState
    implements BaseStateError {
  @override
  final String title;

  @override
  final String message;

  RegionSelectorError({
    required this.title,
    required this.message,
  });

  @override
  List<Object> get props => [
        title,
        message,
      ];
}
