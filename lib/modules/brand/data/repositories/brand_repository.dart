// Package imports:
import 'package:app_jspecas/modules/brand/data/datasources/brand_remote_datasource.dart';
import 'package:app_jspecas/modules/brand/domain/entities/brand.dart';
import 'package:app_jspecas/modules/brand/domain/repositories/brand_repository.dart';
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';

class BrandRepositoryImpl implements BrandRepository {
  final BrandRemoteDataSource remoteDataSource;

  BrandRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  Future<Either<Failure, Brand>> getBrand({
    required String brandId,
  }) async {
    try {
      final remoteCategories = await remoteDataSource.getBrand(brandId);

      return Right(remoteCategories);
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
