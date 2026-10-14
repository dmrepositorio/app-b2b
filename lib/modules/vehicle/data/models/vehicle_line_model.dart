import 'package:app_jspecas/modules/vehicle/domain/entities/vehicle_line.dart';

class VehicleLineModel extends VehicleLine {
  const VehicleLineModel({
    required super.id,
    required super.name,
  });

  factory VehicleLineModel.fromJson({required Map<String, dynamic> json}) {
    return VehicleLineModel(
      id: json['id_line'],
      name: json['name_line'],
    );
  }

  factory VehicleLineModel.fromEntity({required VehicleLine vehicleLine}) {
    return VehicleLineModel(
      id: vehicleLine.id,
      name: vehicleLine.name,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_line': super.id,
      'name_line': super.name,
    };
  }
}
