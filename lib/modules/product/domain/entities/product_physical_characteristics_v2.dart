import 'package:equatable/equatable.dart';

class ProductPhysicalCharacteristicsV2 extends Equatable {
  final double? height;
  final double? width;
  final double? thickness;
  final double? netWeight;
  final double? grossWeight;
  final int? packageQuantity;
  final String? unit;
  final String? dimensionUnit;
  final String? weightUnit;

  const ProductPhysicalCharacteristicsV2({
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
