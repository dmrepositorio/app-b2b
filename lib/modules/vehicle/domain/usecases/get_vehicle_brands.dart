import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/vehicle/domain/entities/vehicle_brand.dart';
import 'package:app_jspecas/modules/vehicle/domain/repositories/vehicle_repository.dart';
import 'package:dartz/dartz.dart';

class GetVehicleBrands
    extends UseCase<List<VehicleBrand>, GetVehicleBrandsParams> {
  final VehicleRepository repository;

  GetVehicleBrands({required this.repository});

  @override
  Future<Either<Failure, List<VehicleBrand>>> call(
      GetVehicleBrandsParams params) async {
    return await repository.getVehicleBrands(
      lineId: params.lineId,
    );
  }
}

class GetVehicleBrandsParams {
  final int lineId;

  GetVehicleBrandsParams({
    required this.lineId,
  });
}
