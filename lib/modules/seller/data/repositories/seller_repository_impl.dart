import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/seller/data/datasources/seller_remote_datasource.dart';
import 'package:app_jspecas/modules/seller/domain/entities/seller.dart';
import 'package:app_jspecas/modules/seller/domain/repositories/seller_repository.dart';
import 'package:dartz/dartz.dart';

class SellerRepositoryImpl implements SellerRepository {
  final SellerRemoteDatasource sellerRemoteDatasource;

  SellerRepositoryImpl({
    required this.sellerRemoteDatasource,
  });

  @override
  Future<Either<Failure, List<Seller>>> getSellersByCompany({
    required String companyId,
  }) async {
    try {
      final sellers = await sellerRemoteDatasource.getSellersByCompany(
        companyId: companyId,
      );

      return Right(sellers);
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
    } catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }
}
