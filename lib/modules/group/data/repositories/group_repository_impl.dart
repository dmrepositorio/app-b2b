// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/group/data/datasources/local_group_datasource.dart';
import 'package:app_jspecas/modules/group/data/datasources/remote_group_datasource.dart';
import 'package:app_jspecas/modules/group/domain/entities/group.dart';
import 'package:app_jspecas/modules/group/domain/repositories/group_repository.dart';

class GroupRepositoryImpl implements GroupRepository {
  final LocalGroupDataSource localDataSource;
  final RemoteGroupDataSource remoteDataSource;

  GroupRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Future<Either<Failure, List<Group>>> getGroups() async {
    try {
      final remoteGroups = await remoteDataSource.getGroups();
      final cacheGroupsResult = await localDataSource.cacheGroups(remoteGroups);

      if (!cacheGroupsResult) {
        return Left(CacheFailure(
          title: 'Erro ao salvar grupos',
          message: 'Não foi possível salvar os grupos localmente',
        ));
      }

      return Right(remoteGroups);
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
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
    // if (await networkInfo.isConnected) {

    // } else {
    //   try {
    //     final localGroups = localDataSource.getGroups();
    //     return Right(localGroups);
    //   } on CacheException catch (e) {
    //     return Left(
    //       CacheFailure(
    //         title: e.title,
    //         message: e.message,
    //       ),
    //     );
    //   } on Exception catch (e) {
    //     return Left(
    //       UnexpectedFailure(
    //         message: e.toString(),
    //       ),
    //     );
    //   }
    // }
  }
}
