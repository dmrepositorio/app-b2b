// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/address/domain/entities/address.dart';
import 'package:app_jspecas/modules/address/domain/repositories/address_repository.dart';

class GetAddressByPostalCode
    extends UseCase<List<Address>, GetAddressByPostalCodeParams> {
  GetAddressByPostalCode({
    required this.repository,
  });

  final AddressRepository repository;

  @override
  Future<Either<Failure, List<Address>>> call(
      GetAddressByPostalCodeParams params) async {
    return repository.getAddressByPostalCode(postalCode: params.postalCode);
  }
}

class GetAddressByPostalCodeParams {
  GetAddressByPostalCodeParams({
    required this.postalCode,
  });

  final String postalCode;
}
