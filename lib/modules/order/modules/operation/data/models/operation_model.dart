// Project imports:
import 'package:app_jspecas/modules/order/modules/operation/domain/entities/operation.dart';

class OperationModel extends Operation {
  const OperationModel({
    required num id,
    required String description,
    required bool active,
    required String? date,
  }) : super(
          id: id,
          description: description,
          active: active,
          date: date,
        );

  factory OperationModel.fromJson({required Map<String, dynamic> json}) {
    return OperationModel(
        id: num.parse(json['codtipoper'].toString()),
        description: json['descroper'],
        active: json['ativo'],
        date: json['dhtipoper']);
  }

  factory OperationModel.fromEntity({required Operation operation}) {
    return OperationModel(
      id: operation.id,
      description: operation.description,
      active: operation.active,
      date: operation.date,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codtipoper': id,
      'descroper': description,
      'ativo': active,
      'dhtipoper': date
    };
  }
}
