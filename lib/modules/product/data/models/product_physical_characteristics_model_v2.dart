import 'package:app_jspecas/modules/product/domain/entities/product_physical_characteristics_v2.dart';

class ProductPhysicalCharacteristicsModelV2
    extends ProductPhysicalCharacteristicsV2 {
  const ProductPhysicalCharacteristicsModelV2({
    double? height,
    double? width,
    double? thickness,
    double? netWeight,
    double? grossWeight,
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

  factory ProductPhysicalCharacteristicsModelV2.fromJson(
    Map<String, dynamic> json,
  ) {
    return ProductPhysicalCharacteristicsModelV2(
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

  factory ProductPhysicalCharacteristicsModelV2.fromEntity(
    ProductPhysicalCharacteristicsV2 entity,
  ) {
    return ProductPhysicalCharacteristicsModelV2(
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
