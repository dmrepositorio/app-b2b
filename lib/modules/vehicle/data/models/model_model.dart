import 'package:app_jspecas/modules/vehicle/domain/entities/model.dart';

class ModelModel extends Model {
  const ModelModel({
    required String name,
    required List<String> engines,
  }) : super(
          name: name,
          engines: engines,
        );

  factory ModelModel.fromJson({required Map<String, dynamic> json}) {
    return ModelModel(
      name: json['name'],
      engines: List<String>.from(json['engines'] ?? []),
    );
  }

  factory ModelModel.fromEntity(Model entity) {
    return ModelModel(
      name: entity.name,
      engines: entity.engines,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'engines': engines,
    };
  }
}
