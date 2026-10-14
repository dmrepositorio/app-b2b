// Package imports:
import 'package:app_jspecas/modules/vehicle/domain/entities/product_vehicle_application.dart';
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/product/domain/repositories/product_repository.dart';

class GetProductApplicationsVehicle extends UseCase<
    List<ProductVehicleApplication>, GetProductApplicationsVehicleParams> {
  final ProductRepository repository;

  GetProductApplicationsVehicle({required this.repository});

  @override
  Future<Either<Failure, List<ProductVehicleApplication>>> call(
    GetProductApplicationsVehicleParams params,
  ) async {
    return await repository.getProductApplications(
      partNumber: params.partNumber,
    );
  }
}

class GetProductApplicationsVehicleParams {
  final String partNumber;

  GetProductApplicationsVehicleParams({
    required this.partNumber,
  });
}
