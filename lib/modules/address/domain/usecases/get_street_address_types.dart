// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/address/domain/entities/street_address_type.dart';
import 'package:app_jspecas/modules/address/domain/repositories/address_repository.dart';

class GetStreetAddressTypes extends UseCase<List<StreetAddressType>, NoParams> {
  final AddressRepository repository;

  GetStreetAddressTypes({required this.repository});

  @override
  Future<Either<Failure, List<StreetAddressType>>> call(NoParams params) {
    return repository.getStreetAddressTypes();
  }
}
