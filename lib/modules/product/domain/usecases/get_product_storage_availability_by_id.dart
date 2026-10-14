// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_storage_availability.dart';
import 'package:app_jspecas/modules/product/domain/repositories/product_repository.dart';

class GetProductStorageAvailabilityById extends UseCase<
    ProductStorageAvailability, GetProductStorageAvailabilityByIdParams> {
  final ProductRepository repository;

  GetProductStorageAvailabilityById({required this.repository});

  @override
  Future<Either<Failure, ProductStorageAvailability>> call(
      GetProductStorageAvailabilityByIdParams params) async {
    return await repository.getProductStorageAvailabilityById(
      productId: params.productId,
    );
  }
}

class GetProductStorageAvailabilityByIdParams {
  final String productId;

  GetProductStorageAvailabilityByIdParams({required this.productId});
}
