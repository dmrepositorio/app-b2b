import 'package:app_jspecas/modules/product/domain/entities/product_physical_characteristics.dart';

class ProductPhysicalCharacteristicsModel
    extends ProductPhysicalCharacteristics {
  const ProductPhysicalCharacteristicsModel({
    num? height,
    num? width,
    num? thickness,
    num? netWeight,
    num? grossWeight,
    int? packageQuantity,
    String? unit,
    String? dimensionUnit,
    String? weightUnit,
  }) : super(
          height: height,
          width: width,
          thickness: thickness,
          netWeight: netWeight,
          grossWeight: grossWeight,
          packageQuantity: packageQuantity,
          unit: unit,
          dimensionUnit: dimensionUnit,
          weightUnit: weightUnit,
        );

  factory ProductPhysicalCharacteristicsModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return ProductPhysicalCharacteristicsModel(
      height: json['altura']?.toDouble(),
      width: json['largura']?.toDouble(),
      thickness: json['espessura']?.toDouble(),
      netWeight: json['pesoliq']?.toDouble(),
      grossWeight: json['pesobruto']?.toDouble(),
      packageQuantity: json['qtd_embalagem'],
      unit: json['unidade'],
      dimensionUnit: json['un_dimensoes'],
      weightUnit: json['un_peso'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'altura': height,
      'largura': width,
      'espessura': thickness,
      'pesoliq': netWeight,
      'pesobruto': grossWeight,
      'qtd_embalagem': packageQuantity,
      'unidade': unit,
      'un_dimensoes': dimensionUnit,
      'un_peso': weightUnit,
    };
  }

  factory ProductPhysicalCharacteristicsModel.fromEntity(
    ProductPhysicalCharacteristics entity,
  ) {
    return ProductPhysicalCharacteristicsModel(
      height: entity.height,
      width: entity.width,
      thickness: entity.thickness,
      netWeight: entity.netWeight,
      grossWeight: entity.grossWeight,
      packageQuantity: entity.packageQuantity,
      unit: entity.unit,
      dimensionUnit: entity.dimensionUnit,
      weightUnit: entity.weightUnit,
    );
  }
}
