import 'package:app_jspecas/modules/vehicle/domain/entities/vehicle_brand.dart';

class VehicleBrandModel extends VehicleBrand {
  const VehicleBrandModel({
    required super.id,
    required super.name,
    required super.lineId,
    required super.brandLineId,
  });

  factory VehicleBrandModel.fromJson({required Map<String, dynamic> json}) {
    return VehicleBrandModel(
      id: json['brand_id'],
      name: json['brand'],
      lineId: json['id_line'],
      brandLineId: json['id_line_brand'],
    );
  }

  factory VehicleBrandModel.fromEntity({required VehicleBrand vehicleBrand}) {
    return VehicleBrandModel(
      id: vehicleBrand.id,
      name: vehicleBrand.name,
      lineId: vehicleBrand.lineId,
      brandLineId: vehicleBrand.brandLineId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'brand_id': super.id,
      'brand': super.name,
      'id_line': super.lineId,
      'id_line_brand': super.brandLineId,
    };
  }
}
