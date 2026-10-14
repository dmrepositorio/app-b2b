// Project imports:
import 'package:app_jspecas/modules/address/domain/entities/street_address_type.dart';

class StreetAddressTypeModel extends StreetAddressType {
  const StreetAddressTypeModel({
    required String value,
    required String description,
  }) : super(
          value: value,
          description: description,
        );

  factory StreetAddressTypeModel.fromJson({
    required Map<String, dynamic> json,
  }) {
    return StreetAddressTypeModel(
      value: json['tipo'],
      description: json['descricao'],
    );
  }

  factory StreetAddressTypeModel.fromEntity({
    required StreetAddressType entity,
  }) {
    return StreetAddressTypeModel(
      value: entity.value,
      description: entity.description,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tipo': value,
      'descricao': description,
    };
  }
}
