import 'package:app_jspecas/modules/vehicle/domain/entities/vehicle_name.dart';

class VehicleNameModel extends VehicleName {
  const VehicleNameModel({
    required super.name,
    required super.brandId,
  });

  factory VehicleNameModel.fromJson({required Map<String, dynamic> json}) {
    return VehicleNameModel(
      name: json['vehicle_name'],
      brandId: json['brand_id'],
    );
  }

  factory VehicleNameModel.fromEntity({required VehicleName vehicleName}) {
    return VehicleNameModel(
      name: vehicleName.name,
      brandId: vehicleName.brandId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vehicle_name': super.name,
      'brand_id': super.brandId,
    };
  }
}
