import 'package:app_jspecas/modules/vehicle/domain/entities/model_detail.dart';

class ModelDetailModel extends ModelDetail {
  const ModelDetailModel({
    required super.brandId,
    required super.model,
    required super.engine,
    required super.configuration,
    required super.name,
  });

  factory ModelDetailModel.fromJson({required Map<String, dynamic> json}) {
    return ModelDetailModel(
      brandId: json['brand_id'],
      model: json['model'],
      engine: json['engine'],
      configuration: json['configuration'],
      name: json['name'],
    );
  }

  factory ModelDetailModel.fromEntity({required ModelDetail modelDetail}) {
    return ModelDetailModel(
      brandId: modelDetail.brandId,
      model: modelDetail.model,
      engine: modelDetail.engine,
      configuration: modelDetail.configuration,
      name: modelDetail.name,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'brand_id': super.brandId,
      'model': super.model,
      'engine': super.engine,
      'configuration': super.configuration,
      'name': super.name,
    };
  }
}
