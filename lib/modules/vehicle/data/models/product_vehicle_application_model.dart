import 'package:app_jspecas/modules/vehicle/domain/entities/product_vehicle_application.dart';

class ProductVehicleApplicationModel extends ProductVehicleApplication {
  const ProductVehicleApplicationModel({
    required int brandId,
    required String brand,
    required String model,
    required String configuration,
    required String engine,
    required String name,
    int? startYear,
    int? endYear,
  }) : super(
          brandId: brandId,
          brand: brand,
          model: model,
          configuration: configuration,
          engine: engine,
          name: name,
          startYear: startYear,
          endYear: endYear,
        );

  factory ProductVehicleApplicationModel.fromJson(Map<String, dynamic> json) {
    return ProductVehicleApplicationModel(
      brandId: json['brand_id'],
      brand: json['brand'],
      model: json['model'],
      configuration: json['configuration'],
      engine: json['engine'],
      name: json['name'],
      startYear: json['start_year'],
      endYear: json['end_year'],
    );
  }

  factory ProductVehicleApplicationModel.fromEntity(
      ProductVehicleApplication entity) {
    return ProductVehicleApplicationModel(
      brandId: entity.brandId,
      brand: entity.brand,
      model: entity.model,
      configuration: entity.configuration,
      engine: entity.engine,
      name: entity.name,
      startYear: entity.startYear,
      endYear: entity.endYear,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'brand_id': brandId,
      'brand': brand,
      'model': model,
      'configuration': configuration,
      'engine': engine,
      'name': name,
      'start_year': startYear,
      'end_year': endYear,
    };
  }
}
