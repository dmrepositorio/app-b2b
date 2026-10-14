// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/address/domain/entities/city.dart';
import 'package:app_jspecas/modules/address/domain/repositories/address_repository.dart';

class CreateCity extends UseCase<City, CreateCityParams> {
  CreateCity({
    required this.repository,
  });

  final AddressRepository repository;

  @override
  Future<Either<Failure, City>> call(CreateCityParams params) async {
    return repository.createCity(
      name: params.name,
      federalUnitId: params.federalUnitId,
    );
  }
}

class CreateCityParams {
  final String name;
  final String federalUnitId;

  CreateCityParams({
    required this.name,
    required this.federalUnitId,
  });
}
