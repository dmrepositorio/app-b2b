import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/vehicle/domain/entities/vehicle_line.dart';
import 'package:app_jspecas/modules/vehicle/domain/repositories/vehicle_repository.dart';
import 'package:dartz/dartz.dart';

class GetVehicleLines extends UseCase<List<VehicleLine>, NoParams> {
  final VehicleRepository repository;

  GetVehicleLines({required this.repository});

  @override
  Future<Either<Failure, List<VehicleLine>>> call(NoParams params) async {
    return await repository.getVehicleLines();
  }
}
