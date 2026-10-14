// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/princing_table/data/datasources/local_pricing_table_datasource.dart';
import 'package:app_jspecas/modules/princing_table/data/datasources/remote_pricing_table_datasource.dart';
import 'package:app_jspecas/modules/princing_table/data/models/pricing_table_model.dart';
import 'package:app_jspecas/modules/princing_table/domain/entities/pricing_table.dart';
import 'package:app_jspecas/modules/princing_table/domain/repositories/pricing_table_repository.dart';

class PricingTableRepositoryImpl extends PricingTableRepository {
  final LocalPricingTableDataSource localDataSource;
  final RemotePricingTableDataSource remoteDataSource;

  PricingTableRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Future<Either<Failure, PricingTable>> getPricingTable(
      {required num id}) async {
    try {
      final remotePricingTable = await remoteDataSource.getPricingTable(id: id);
      final cachePricingTableResult = await localDataSource.cachePricingTable(
          pricingTableToCache: remotePricingTable);

      if (!cachePricingTableResult) {
        return Left(
          CacheFailure(
            title: 'Erro ao salvar tabela de preços',
            message: 'Nenhuma tabela de preços',
          ),
        );
      }
      return Right(remotePricingTable);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          title: e.title,
          message: e.message,
          statusCode: e.statusCode,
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
    //     final localPricingTable = localDataSource.getPricingTable();
    //     return Right(localPricingTable);
    //   } on ServerException catch (e) {
    //     return Left(
    //       ServerFailure(
    //         title: e.title,
    //         message: e.message,
    //         statusCode: e.statusCode,
    //       ),
    //     );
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
  Either<Failure, PricingTable> getCachedPricingTable() {
    try {
      final localPricingTable = localDataSource.getPricingTable();
      return Right(localPricingTable);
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
  Future<Either<Failure, void>> savePricingTable(
      {required PricingTable pricingTable}) async {
    try {
      final cachePricingTableResult = await localDataSource.cachePricingTable(
        pricingTableToCache:
            PricingTableModel.fromEntity(pricingTable: pricingTable),
      );

      if (!cachePricingTableResult) {
        return Left(
          CacheFailure(
            title: 'Erro ao salvar tabela de preços',
            message: 'Nenhuma tabela de preços',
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
  Future<Either<Failure, void>> deletePricingTable() async {
    try {
      final result = await localDataSource.deletePricingTable();

      if (!result) {
        return Left(
          CacheFailure(
            title: 'Erro Local',
            message: 'Não foi possível apagar a tabela de preços',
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
}
