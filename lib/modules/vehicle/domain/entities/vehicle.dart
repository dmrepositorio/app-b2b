import 'package:app_jspecas/modules/vehicle/domain/entities/model.dart';
import 'package:equatable/equatable.dart';

class Vehicle extends Equatable {
  final String? brand;
  final int? madeYear;
  final int? modelYear;
  final String? chassis;
  final List<Model> models;

  const Vehicle({
    required this.brand,
    required this.madeYear,
    required this.modelYear,
    required this.chassis,
    required this.models,
  });

  @override
  List<Object?> get props => [brand, madeYear, modelYear, chassis, models];
}
