import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/vehicle/domain/entities/model_detail.dart';
import 'package:app_jspecas/modules/vehicle/domain/repositories/vehicle_repository.dart';
import 'package:dartz/dartz.dart';

class GetVehicleModels
    extends UseCase<List<ModelDetail>, GetVehicleModelsParams> {
  final VehicleRepository repository;

  GetVehicleModels({required this.repository});

  @override
  Future<Either<Failure, List<ModelDetail>>> call(
      GetVehicleModelsParams params) async {
    return await repository.getVehicleModels(
      brandId: params.brandId,
      name: params.name,
    );
  }
}

class GetVehicleModelsParams {
  final int brandId;
  final String name;

  GetVehicleModelsParams({
    required this.brandId,
    required this.name,
  });
}
