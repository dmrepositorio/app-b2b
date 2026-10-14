import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:app_jspecas/modules/product/domain/repositories/product_repository.dart';
import 'package:dartz/dartz.dart';

class SearchProductsByVehicle
    extends UseCase<List<ProductListing>, SearchProductsByVehicleParams> {
  final ProductRepository repository;

  SearchProductsByVehicle({required this.repository});

  @override
  Future<Either<Failure, List<ProductListing>>> call(
      SearchProductsByVehicleParams params) async {
    return await repository.searchProductsByVehicle(
      vehicleSpecs: params.vehicleSpecs,
    );
  }
}

class SearchProductsByVehicleParams {
  final VehicleDTO vehicleSpecs;

  SearchProductsByVehicleParams({required this.vehicleSpecs});
}
