// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/region/data/datasources/local_region_datasource.dart';
import 'package:app_jspecas/modules/region/data/datasources/remote_region_datasource.dart';
import 'package:app_jspecas/modules/region/data/models/region_model.dart';
import 'package:app_jspecas/modules/region/domain/entities/region.dart';
import 'package:app_jspecas/modules/region/domain/repositories/region_repository.dart';

class RegionRepositoryImpl implements RegionRepository {
  final RemoteRegionDataSource remoteRegionDataSource;
  final LocalRegionDataSource localRegionDataSource;

  RegionRepositoryImpl({
    required this.remoteRegionDataSource,
    required this.localRegionDataSource,
  });

  @override
  Future<Either<Failure, List<Region>>> getRegions() async {
    try {
      final remoteRegions = await remoteRegionDataSource.getRegions();
      final cacheRegionsResult = await localRegionDataSource.cacheRegions(
          regionsToCache: remoteRegions);

      if (!cacheRegionsResult) {
        return Left(
          CacheFailure(
            title: 'Erro ao salvar regiões',
            message: 'Nenhuma região encontrada',
          ),
        );
      }

      return Right(remoteRegions);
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
    //     final localRegions = localRegionDataSource.getRegions();

    //     return Right(localRegions);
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

  @override
  Future<Either<Failure, void>> saveRegion(Region region) async {
    try {
      final RegionModel regionModel = RegionModel.fromEntity(region: region);

      final cacheRegionResult =
          await localRegionDataSource.cacheRegion(regionToCache: regionModel);

      if (!cacheRegionResult) {
        return Left(
          CacheFailure(
            title: 'Erro ao salvar região',
            message: 'Nenhuma região encontrada',
          ),
        );
      }

      return const Right(null);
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
  }

  @override
  Either<Failure, Region> getCachedRegion() {
    try {
      final RegionModel regionModel = localRegionDataSource.getRegion();

      return Right(regionModel);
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
  }
}
