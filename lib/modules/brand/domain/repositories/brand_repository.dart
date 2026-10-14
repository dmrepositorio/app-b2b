// Package imports:
import 'package:app_jspecas/modules/brand/domain/entities/brand.dart';
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';

abstract class BrandRepository {
  Future<Either<Failure, Brand>> getBrand({required String brandId});
}
