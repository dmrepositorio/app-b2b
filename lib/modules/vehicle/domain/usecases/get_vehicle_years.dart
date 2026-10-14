import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/vehicle/domain/repositories/vehicle_repository.dart';
import 'package:dartz/dartz.dart';

class GetVehicleYears extends UseCase<List<int>, GetVehicleYearsParams> {
  final VehicleRepository repository;

  GetVehicleYears({required this.repository});

  @override
  Future<Either<Failure, List<int>>> call(GetVehicleYearsParams params) async {
    return await repository.getVehicleYears(
      brandId: params.brandId,
      name: params.name,
      model: params.model,
      engine: params.engine,
      configuration: params.configuration,
    );
  }
}

class GetVehicleYearsParams {
  final int brandId;
  final String name;
  final String model;
  final String engine;
  final String configuration;

  GetVehicleYearsParams({
    required this.brandId,
    required this.name,
    required this.model,
    required this.engine,
    required this.configuration,
  });
}
