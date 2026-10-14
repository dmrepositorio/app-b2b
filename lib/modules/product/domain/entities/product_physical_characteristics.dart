import 'package:equatable/equatable.dart';

class ProductPhysicalCharacteristics extends Equatable {
  final num? height;
  final num? width;
  final num? thickness;
  final num? netWeight;
  final num? grossWeight;
  final int? packageQuantity;
  final String? unit;
  final String? dimensionUnit;
  final String? weightUnit;

  const ProductPhysicalCharacteristics({
    this.height,
    this.width,
    this.thickness,
    this.netWeight,
    this.grossWeight,
    this.packageQuantity,
    this.unit,
    this.dimensionUnit,
    this.weightUnit,
  });

  @override
  List<Object?> get props => [
        height,
        width,
        thickness,
        netWeight,
        grossWeight,
        packageQuantity,
        unit,
        dimensionUnit,
        weightUnit,
      ];
}
