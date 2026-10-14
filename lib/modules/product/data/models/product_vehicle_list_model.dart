import 'package:app_jspecas/modules/product/data/models/product_listing_model.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_vehicle_list.dart';
import 'package:app_jspecas/modules/vehicle/data/models/vehicle_model.dart';

class ProductVehicleListModel extends ProductVehicleList {
  const ProductVehicleListModel({
    required VehicleModel vehicle,
    required List<ProductListingModel> products,
  }) : super(
          vehicle: vehicle,
          products: products,
        );

  factory ProductVehicleListModel.fromJson({
    required Map<String, dynamic> json,
  }) {
    return ProductVehicleListModel(
      vehicle: VehicleModel.fromJson(json: json['veiculo']),
      products: List<ProductListingModel>.from(
        json['itens']?.map((x) => ProductListingModel.fromJson(json: x)) ?? [],
      ),
    );
  }

  factory ProductVehicleListModel.fromEntity(ProductVehicleList entity) {
    return ProductVehicleListModel(
      vehicle: VehicleModel.fromEntity(entity.vehicle),
      products: entity.products.isNotEmpty
          ? entity.products
              .map((e) => ProductListingModel.fromEntity(productListing: e))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'veiculo': VehicleModel.fromEntity(vehicle).toJson(),
      'itens': products
          .map(
              (e) => ProductListingModel.fromEntity(productListing: e).toJson())
          .toList(),
    };
  }
}
