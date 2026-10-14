import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/vehicle/data/datasources/vehicle_remote_datasource.dart';
import 'package:app_jspecas/modules/vehicle/domain/entities/model_detail.dart';
import 'package:app_jspecas/modules/vehicle/domain/entities/vehicle_brand.dart';
import 'package:app_jspecas/modules/vehicle/domain/entities/vehicle_line.dart';
import 'package:app_jspecas/modules/vehicle/domain/entities/vehicle_name.dart';
import 'package:app_jspecas/modules/vehicle/domain/repositories/vehicle_repository.dart';
import 'package:dartz/dartz.dart';

class VehicleRepositoryImpl implements VehicleRepository {
  final VehicleRemoteDatasource vehicleRemoteDatasource;

  VehicleRepositoryImpl({
    required this.vehicleRemoteDatasource,
  });

  @override
  Future<Either<Failure, List<VehicleLine>>> getVehicleLines() async {
    try {
      final lines = await vehicleRemoteDatasource.getVehicleLines();
      return Right(lines);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<VehicleBrand>>> getVehicleBrands({
    required int lineId,
  }) async {
    try {
      final brands =
          await vehicleRemoteDatasource.getVehicleBrands(lineId: lineId);
      return Right(brands);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<ModelDetail>>> getVehicleModels({
    required int brandId,
    required String name,
  }) async {
    try {
      final models = await vehicleRemoteDatasource.getVehicleModels(
        brandId: brandId,
        name: name,
      );
      return Right(models);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<VehicleName>>> getVehicleNames({
    required int brandId,
  }) async {
    try {
      final names = await vehicleRemoteDatasource.getVehicleNames(
        brandId: brandId,
      );
      return Right(names);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<int>>> getVehicleYears({
    required int brandId,
    required String name,
    required String model,
    required String engine,
    required String configuration,
  }) async {
    try {
      final years = await vehicleRemoteDatasource.getVehicleYears(
        brandId: brandId,
        name: name,
        model: model,
        engine: engine,
        configuration: configuration,
      );
      return Right(years);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }
}
