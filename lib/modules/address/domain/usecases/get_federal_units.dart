// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/address/domain/entities/federal_unit.dart';
import 'package:app_jspecas/modules/address/domain/repositories/address_repository.dart';

class GetFederalUnits extends UseCase<List<FederalUnit>, NoParams> {
  final AddressRepository repository;

  GetFederalUnits({required this.repository});

  @override
  Future<Either<Failure, List<FederalUnit>>> call(NoParams params) {
    return repository.getFederalUnits();
  }
}
