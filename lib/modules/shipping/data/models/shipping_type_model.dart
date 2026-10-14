// Project imports:
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_type.dart';

class ShippingTypeModel extends ShippingType {
  const ShippingTypeModel({
    String? name,
    String? value,
  }) : super(
          name: name,
          value: value,
        );

  factory ShippingTypeModel.fromJson({required Map<String, dynamic> json}) {
    return ShippingTypeModel(
      name: json['opcao'],
      value: json['valor'],
    );
  }

  factory ShippingTypeModel.fromEntity({required ShippingType entity}) {
    return ShippingTypeModel(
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
