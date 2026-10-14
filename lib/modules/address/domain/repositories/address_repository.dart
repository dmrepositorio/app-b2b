// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/address/domain/entities/address.dart';
import 'package:app_jspecas/modules/address/domain/entities/city.dart';
import 'package:app_jspecas/modules/address/domain/entities/federal_unit.dart';
import 'package:app_jspecas/modules/address/domain/entities/neighborhood.dart';
import 'package:app_jspecas/modules/address/domain/entities/street_address.dart';
import 'package:app_jspecas/modules/address/domain/entities/street_address_type.dart';

abstract interface class AddressRepository {
  Future<Either<Failure, List<FederalUnit>>> getFederalUnits();
  Future<Either<Failure, List<StreetAddressType>>> getStreetAddressTypes();
  Future<Either<Failure, List<Address>>> getAddressByPostalCode({
    required String postalCode,
  });

  Future<Either<Failure, List<StreetAddress>>> searchStreetAddress({
    required String query,
  });
  Future<Either<Failure, List<Neighborhood>>> searchNeighborhood({
    required String query,
  });
  Future<Either<Failure, List<City>>> searchCity({
    required String query,
  });

  Future<Either<Failure, StreetAddress>> createStreetAddress({
    required String type,
    required String description,
  });

  Future<Either<Failure, Neighborhood>> createNeighborhood({
    required String name,
  });

  Future<Either<Failure, City>> createCity({
    required String name,
    required String federalUnitId,
  });
}
