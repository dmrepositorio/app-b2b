// Project imports:
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_option.dart';

class ShippingOptionModel extends ShippingOption {
  const ShippingOptionModel({
    String? name,
    String? value,
  }) : super(
          name: name,
          value: value,
        );

  factory ShippingOptionModel.fromJson({required Map<String, dynamic> json}) {
    return ShippingOptionModel(
      name: json['opcao'],
      value: json['valor'],
    );
  }

  factory ShippingOptionModel.fromEntity({required ShippingOption entity}) {
    return ShippingOptionModel(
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
