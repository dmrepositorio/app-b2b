import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_vehicle_list.dart';
import 'package:app_jspecas/modules/product/domain/repositories/product_repository.dart';
import 'package:dartz/dartz.dart';

class SearchProductsByLicensePlate
    extends UseCase<ProductVehicleList, SearchProductsByLicensePlateParams> {
  final ProductRepository repository;

  SearchProductsByLicensePlate({required this.repository});

  @override
  Future<Either<Failure, ProductVehicleList>> call(
      SearchProductsByLicensePlateParams params) {
    return repository.searchProductsByLicensePlate(
      licensePlate: params.licensePlate,
    );
  }
}

class SearchProductsByLicensePlateParams {
  final String licensePlate;

  SearchProductsByLicensePlateParams({
    required this.licensePlate,
  });
}
