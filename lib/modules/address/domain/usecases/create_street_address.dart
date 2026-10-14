// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/address/domain/entities/street_address.dart';
import 'package:app_jspecas/modules/address/domain/repositories/address_repository.dart';

class CreateStreetAddress
    extends UseCase<StreetAddress, CreateStreetAddressParams> {
  CreateStreetAddress({
    required this.repository,
  });

  final AddressRepository repository;

  @override
  Future<Either<Failure, StreetAddress>> call(
      CreateStreetAddressParams params) async {
    return repository.createStreetAddress(
      type: params.type,
      description: params.description,
    );
  }
}

class CreateStreetAddressParams {
  final String type;
  final String description;
  CreateStreetAddressParams({
    required this.type,
    required this.description,
  });
}
