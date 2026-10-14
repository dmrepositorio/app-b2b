// Project imports:
import 'package:app_jspecas/modules/order/modules/output_type/domain/entities/output_type.dart';

class OutputTypeModel extends OutputType {
  const OutputTypeModel({
    final String? name,
    final String? value,
  }) : super(
          name: name,
          value: value,
        );

  factory OutputTypeModel.fromJson({required Map<String, dynamic> json}) {
    return OutputTypeModel(
      name: json['opcao'],
      value: json['valor'],
    );
  }

  factory OutputTypeModel.fromEntity({required OutputType entity}) {
    return OutputTypeModel(
      name: entity.name,
      value: entity.value,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'opcao': name,
      'valor': value,
    };
  }
}
