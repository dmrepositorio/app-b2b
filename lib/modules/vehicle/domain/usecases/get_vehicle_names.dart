import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/vehicle/domain/entities/vehicle_name.dart';
import 'package:app_jspecas/modules/vehicle/domain/repositories/vehicle_repository.dart';
import 'package:dartz/dartz.dart';

class GetVehicleNames
    extends UseCase<List<VehicleName>, GetVehicleNamesParams> {
  final VehicleRepository repository;

  GetVehicleNames({required this.repository});

  @override
  Future<Either<Failure, List<VehicleName>>> call(
      GetVehicleNamesParams params) async {
    return await repository.getVehicleNames(
      brandId: params.brandId,
    );
  }
}

class GetVehicleNamesParams {
  final int brandId;

  GetVehicleNamesParams({
    required this.brandId,
  });
}
