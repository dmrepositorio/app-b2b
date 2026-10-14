// Project imports:
import 'package:app_jspecas/modules/address/data/models/city_model.dart';
import 'package:app_jspecas/modules/address/data/models/federal_unit_model.dart';
import 'package:app_jspecas/modules/address/data/models/neighborhood_model.dart';
import 'package:app_jspecas/modules/address/data/models/street_address_model.dart';
import 'package:app_jspecas/modules/address/domain/entities/address.dart';

class AddressModel extends Address {
  const AddressModel({
    required String postalCode,
    required StreetAddressModel streetAddress,
    required NeighborhoodModel neighborhood,
    required CityModel city,
    required FederalUnitModel federalUnit,
  }) : super(
          postalCode: postalCode,
          streetAddress: streetAddress,
          neighborhood: neighborhood,
          city: city,
          federalUnit: federalUnit,
        );

  factory AddressModel.fromJson({required Map<String, dynamic> json}) {
    return AddressModel(
      postalCode: json['cep'],
      streetAddress: StreetAddressModel.fromJson(json: json['endereco']),
      neighborhood: NeighborhoodModel.fromJson(json: json['bairro']),
      city: CityModel.fromJson(json: json['cidade']),
      federalUnit: FederalUnitModel.fromJson(json: json['uf']),
    );
  }

  factory AddressModel.fromEntity({required Address address}) {
    return AddressModel(
      postalCode: address.postalCode,
      streetAddress:
          StreetAddressModel.fromEntity(entity: address.streetAddress),
      neighborhood: NeighborhoodModel.fromEntity(entity: address.neighborhood),
      city: CityModel.fromEntity(entity: address.city),
      federalUnit: FederalUnitModel.fromEntity(entity: address.federalUnit),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cep': postalCode,
      'endereco': StreetAddressModel.fromEntity(entity: streetAddress).toJson(),
      'bairro': NeighborhoodModel.fromEntity(entity: neighborhood).toJson(),
      'cidade': CityModel.fromEntity(entity: city).toJson(),
      'uf': FederalUnitModel.fromEntity(entity: federalUnit).toJson(),
    };
  }

  AddressModel copyWith({
    String? postalCode,
    StreetAddressModel? streetAddress,
    NeighborhoodModel? neighborhood,
    CityModel? city,
    FederalUnitModel? federalUnit,
  }) {
    return AddressModel(
      postalCode: postalCode ?? this.postalCode,
      streetAddress: streetAddress ??
          StreetAddressModel.fromEntity(entity: this.streetAddress),
      neighborhood: neighborhood ??
          NeighborhoodModel.fromEntity(entity: this.neighborhood),
      city: city ?? CityModel.fromEntity(entity: this.city),
      federalUnit:
          federalUnit ?? FederalUnitModel.fromEntity(entity: this.federalUnit),
    );
  }
}
