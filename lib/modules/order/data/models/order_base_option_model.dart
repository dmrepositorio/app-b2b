// Project imports:
import 'package:app_jspecas/modules/order/domain/entities/order_base_option.dart';

class OrderBaseOptionModel extends OrderBaseOption {
  const OrderBaseOptionModel({
    final String? name,
    final String? value,
  }) : super(
          name: name,
          value: value,
        );

  factory OrderBaseOptionModel.fromJson({required Map<String, dynamic> json}) {
    return OrderBaseOptionModel(
      name: json['opcao'],
      value: json['valor'],
    );
  }

  factory OrderBaseOptionModel.fromEntity({required OrderBaseOption entity}) {
    return OrderBaseOptionModel(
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
