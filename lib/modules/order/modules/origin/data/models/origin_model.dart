// Project imports:
import 'package:app_jspecas/modules/order/modules/origin/domain/entities/origin.dart';

class OriginModel extends Origin {
  const OriginModel({
    required final num id,
    required final String description,
    required final bool active,
  }) : super(
          id: id,
          description: description,
          active: active,
        );

  factory OriginModel.fromJson({required Map<String, dynamic> json}) {
    return OriginModel(
      id: num.parse(json['codnat'].toString()),
      description: json['descrnat'],
      active: json['ativa'],
    );
  }

  factory OriginModel.fromEntity({required Origin origin}) {
    return OriginModel(
      id: origin.id,
      description: origin.description,
      active: origin.active,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codnat': id,
      'descrnat': description,
      'ativa': active,
    };
  }
}
