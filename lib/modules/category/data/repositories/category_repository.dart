// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/category/data/datasources/category_local_datasource.dart';
import 'package:app_jspecas/modules/category/data/datasources/category_remote_datasource.dart';
import 'package:app_jspecas/modules/category/domain/entities/category.dart';
import 'package:app_jspecas/modules/category/domain/repositories/category_repository.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryLocalDataSource localDataSource;
  final CategoryRemoteDataSource remoteDataSource;

  CategoryRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });
  @override
  Future<Either<Failure, Category>> getCategory({
    required String categoryId,
  }) async {
    try {
      final remoteCategories = await remoteDataSource.getCategory(categoryId);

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
