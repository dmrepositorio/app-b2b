// Package imports:
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_cubit.dart';
import 'package:equatable/equatable.dart';

// Project imports:

class ProductSearchHistory extends Equatable {
  final String product;
  final DateTime createdAt;
  final ProductSearchType searchType;
  final VehicleDTO? vehicleSpecs;

  const ProductSearchHistory({
    required this.product,
    required this.createdAt,
    this.searchType = ProductSearchType.all,
    this.vehicleSpecs,
  });

  @override
  List<Object?> get props => [
        product,
        createdAt,
        searchType,
        vehicleSpecs,
      ];
}
