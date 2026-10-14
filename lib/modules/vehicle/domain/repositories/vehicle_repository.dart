import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/vehicle/domain/entities/model_detail.dart';
import 'package:app_jspecas/modules/vehicle/domain/entities/vehicle_brand.dart';
import 'package:app_jspecas/modules/vehicle/domain/entities/vehicle_line.dart';
import 'package:app_jspecas/modules/vehicle/domain/entities/vehicle_name.dart';
import 'package:dartz/dartz.dart';

abstract interface class VehicleRepository {
  Future<Either<Failure, List<VehicleLine>>> getVehicleLines();

  Future<Either<Failure, List<VehicleBrand>>> getVehicleBrands({
    required int lineId,
  });

  Future<Either<Failure, List<VehicleName>>> getVehicleNames({
    required int brandId,
  });

  Future<Either<Failure, List<ModelDetail>>> getVehicleModels({
    required int brandId,
    required String name,
  });

  Future<Either<Failure, List<int>>> getVehicleYears({
    required int brandId,
    required String name,
    required String model,
    required String engine,
    required String configuration,
  });
}
