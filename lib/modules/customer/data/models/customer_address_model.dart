// Project imports:
import 'package:app_jspecas/modules/customer/domain/entities/customer_address.dart';

class CustomerAddressModel extends CustomerAddress {
  const CustomerAddressModel({
    final String? postalCode,
    final num? cityId,
    final num? neighborhoodId,
    final num? id,
    final String? number,
    final String? complement,
  }) : super(
          postalCode: postalCode,
          cityId: cityId,
          neighborhoodId: neighborhoodId,
          id: id,
          number: number,
          complement: complement,
        );

  CustomerAddressModel copyWith({
    String? postalCode,
    num? cityId,
    num? neighborhoodId,
    num? id,
    String? number,
    String? complement,
  }) {
    return CustomerAddressModel(
      postalCode: postalCode ?? this.postalCode,
      cityId: cityId ?? this.cityId,
      neighborhoodId: neighborhoodId ?? this.neighborhoodId,
      id: id ?? this.id,
      number: number ?? this.number,
      complement: complement ?? this.complement,
    );
  }

  factory CustomerAddressModel.fromJson({required Map<String, dynamic> json}) {
    return CustomerAddressModel(
      postalCode: json['cep'],
      cityId: num.tryParse(json['codcid'].toString()),
      neighborhoodId: num.tryParse(json['codbai'].toString()),
      id: num.tryParse(json['codend'].toString()),
      number: json['numend'],
      complement: json['complemento'],
    );
  }

  factory CustomerAddressModel.fromEntity(
      {required CustomerAddress customerAddress}) {
    return CustomerAddressModel(
      postalCode: customerAddress.postalCode,
      cityId: customerAddress.cityId,
      neighborhoodId: customerAddress.neighborhoodId,
      id: customerAddress.id,
      number: customerAddress.number,
      complement: customerAddress.complement,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cep': postalCode,
      'codcid': cityId,
      'codbai': neighborhoodId,
      'codend': id,
      'numend': number,
      'complemento': complement,
    };
  }
}
