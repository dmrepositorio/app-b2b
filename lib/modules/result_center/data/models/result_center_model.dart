// Project imports:
import 'package:app_jspecas/modules/result_center/domain/entities/result_center.dart';

class ResultCenterModel extends ResultCenter {
  const ResultCenterModel({
    num? id,
    num? parentId,
    String? description,
  }) : super(
          id: id,
          parentId: parentId,
          description: description,
        );

  factory ResultCenterModel.fromJson({required Map<String, dynamic> json}) {
    late final dynamic parent;
    if (json['codcencusp'] != null) {
      parent = json['codcencusp'];
    } else {
      parent = json['codcencuspai'];
    }

    return ResultCenterModel(
      id: num.parse(json['codcencus'].toString()),
      parentId: num.parse(parent.toString()),
      description: json['descrcencus'],
    );
  }

  factory ResultCenterModel.fromEntity({required ResultCenter resultCenter}) {
    return ResultCenterModel(
      id: resultCenter.id,
      parentId: resultCenter.parentId,
      description: resultCenter.description,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codcencus': id,
      'codcencuspai': parentId,
      'descrcencus': description,
    };
  }
}
