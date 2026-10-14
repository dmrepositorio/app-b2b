import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/home/modules/content/data/datasources/home_content_remote_data_source.dart';
import 'package:app_jspecas/modules/home/modules/content/domain/repositories/home_content_repository.dart';
import 'package:contentful_api/core/enum/types_entry_contentful.dart';
import 'package:contentful_api/core/model/mapping/mapping_entrys.dart';
import 'package:dartz/dartz.dart';

class HomeContentRepositoryImpl implements HomeContentRepository {
  final HomeContentRemoteDataSource homeContentRemoteDataSource;

  HomeContentRepositoryImpl({
    required this.homeContentRemoteDataSource,
  });

  @override
  Future<Either<Failure, Components>> getHomeContentComponents({
    required CoreTypeEntry coreTypeEntry,
  }) async {
    try {
      final response = await homeContentRemoteDataSource
          .getHomeContentComponents(coreTypeEntry: coreTypeEntry);

      return Right(response);
    } catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }
}
