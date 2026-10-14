// Project imports:
import 'package:app_jspecas/modules/address/domain/entities/street_address.dart';

class StreetAddressModel extends StreetAddress {
  const StreetAddressModel({
    String? type,
    required int id,
    required String name,
  }) : super(
          type: type,
          id: id,
          name: name,
        );

  factory StreetAddressModel.fromJson({required Map<String, dynamic> json}) {
    return StreetAddressModel(
      type: json['tipo'],
      id: json['codend'] is String ? int.parse(json['codend']) : json['codend'],
      name: json['nomeend'],
    );
  }

  factory StreetAddressModel.fromEntity({required StreetAddress entity}) {
    return StreetAddressModel(
      type: entity.type,
      id: entity.id,
      name: entity.name,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tipo': type,
      'codend': id,
      'nomeend': name,
    };
  }

  StreetAddressModel copyWith({
    int? id,
    String? type,
    String? name,
  }) {
    return StreetAddressModel(
      id: id ?? this.id,
      type: type ?? this.type,
      name: name ?? this.name,
    );
  }
}
