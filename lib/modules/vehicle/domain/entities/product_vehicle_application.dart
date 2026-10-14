import 'package:equatable/equatable.dart';

class ProductVehicleApplication extends Equatable {
  final int brandId;
  final String brand;
  final String model;
  final String configuration;
  final String engine;
  final String name;
  final int? startYear;
  final int? endYear;

  const ProductVehicleApplication({
    required this.brandId,
    required this.brand,
    required this.model,
    required this.configuration,
    required this.engine,
    required this.name,
    this.startYear,
    this.endYear,
  });

  @override
  List<Object?> get props => [
        brandId,
        brand,
        model,
        configuration,
        engine,
        name,
        startYear,
        endYear,
      ];
}
