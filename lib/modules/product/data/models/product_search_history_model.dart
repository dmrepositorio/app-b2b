// Project imports:
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_search_history.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_cubit.dart';

class ProductSearchHistoryModel extends ProductSearchHistory {
  const ProductSearchHistoryModel({
    required String product,
    required DateTime createdAt,
    ProductSearchType searchType = ProductSearchType.all,
    VehicleDTO? vehicleSpecs,
  }) : super(
          product: product,
          createdAt: createdAt,
          searchType: searchType,
          vehicleSpecs: vehicleSpecs,
        );

  factory ProductSearchHistoryModel.fromJson(
      {required Map<String, dynamic> json}) {
    return ProductSearchHistoryModel(
      product: json['product'],
      createdAt: DateTime.parse(json['createdAt']),
      searchType: json['searchType'] == null
          ? ProductSearchType.all
          : ProductSearchType.values[json['searchType']],
      vehicleSpecs: json['vehicleSpecs'] == null
          ? null
          : VehicleDTO.fromJson(json['vehicleSpecs']),
    );
  }

  factory ProductSearchHistoryModel.fromEntity(ProductSearchHistory entity) {
    return ProductSearchHistoryModel(
      product: entity.product,
      createdAt: entity.createdAt,
      searchType: entity.searchType,
      vehicleSpecs: entity.vehicleSpecs,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product': product,
      'createdAt': createdAt.toIso8601String(),
      'searchType': searchType.index,
      'vehicleSpecs': vehicleSpecs?.toJson(),
    };
  }
}
