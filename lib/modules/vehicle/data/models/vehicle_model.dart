import 'package:app_jspecas/modules/vehicle/data/models/model_model.dart';
import 'package:app_jspecas/modules/vehicle/domain/entities/vehicle.dart';

class VehicleModel extends Vehicle {
  const VehicleModel({
    String? brand,
    int? madeYear,
    int? modelYear,
    String? chassis,
    required List<ModelModel> models,
  }) : super(
          brand: brand,
          madeYear: madeYear,
          modelYear: modelYear,
          chassis: chassis,
          models: models,
        );

  factory VehicleModel.fromJson({required Map<String, dynamic> json}) {
    return VehicleModel(
      brand: json['brand'],
      madeYear: json['madeYear'],
      modelYear: json['modelYear'],
      chassis: json['chassis'],
      models: List<ModelModel>.from(
          json['models']?.map((x) => ModelModel.fromJson(json: x)) ?? []),
    );
  }

  factory VehicleModel.fromEntity(Vehicle entity) {
    return VehicleModel(
      brand: entity.brand,
      madeYear: entity.madeYear,
      modelYear: entity.modelYear,
      chassis: entity.chassis,
      models: entity.models.isNotEmpty
          ? entity.models.map((e) => ModelModel.fromEntity(e)).toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'brand': brand,
      'madeYear': madeYear,
      'modelYear': modelYear,
      'chassis': chassis,
      'models': models.map((e) => ModelModel.fromEntity(e).toJson()).toList(),
    };
  }
}
