// Package imports:
import 'package:app_jspecas/modules/brand/domain/entities/brand.dart';
import 'package:app_jspecas/modules/brand/domain/repositories/brand_repository.dart';
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';

class GetBrand extends UseCase<Brand?, GetBrandParams> {
  final BrandRepository repository;
  GetBrand({required this.repository});

  @override
  Future<Either<Failure, Brand?>> call(GetBrandParams params) {
    return repository.getBrand(brandId: params.brandId);
  }
}

class GetBrandParams {
  final String brandId;
  GetBrandParams({required this.brandId});
}
