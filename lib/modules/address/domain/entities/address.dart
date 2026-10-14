// Package imports:
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/modules/address/domain/entities/city.dart';
import 'package:app_jspecas/modules/address/domain/entities/federal_unit.dart';
import 'package:app_jspecas/modules/address/domain/entities/neighborhood.dart';
import 'package:app_jspecas/modules/address/domain/entities/street_address.dart';

enum AddressItemType {
  address,
  neighborhood,
  city,
}

extension AddressItemTypeExtension on AddressItemType {
  String get name {
    switch (this) {
      case AddressItemType.address:
        return 'address';
      case AddressItemType.neighborhood:
        return 'neighborhood';
      case AddressItemType.city:
        return 'city';
    }
  }
}

class Address extends Equatable {
  final String postalCode;
  final StreetAddress streetAddress;
  final Neighborhood neighborhood;
  final City city;
  final FederalUnit federalUnit;

  const Address({
    required this.postalCode,
    required this.streetAddress,
    required this.neighborhood,
    required this.city,
    required this.federalUnit,
  });

  const Address.empty()
      : postalCode = '',
        streetAddress = const StreetAddress.empty(),
        neighborhood = const Neighborhood.empty(),
        city = const City.empty(),
        federalUnit = const FederalUnit.empty();

  @override
  List<Object?> get props => [
        postalCode,
        streetAddress,
        neighborhood,
        city,
        federalUnit,
      ];
}
