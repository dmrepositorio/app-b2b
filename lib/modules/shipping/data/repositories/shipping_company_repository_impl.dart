// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/shipping/data/datasources/shipping_company/shipping_company_local_datasource.dart';
import 'package:app_jspecas/modules/shipping/data/datasources/shipping_company/shipping_company_remote_datasource.dart';
import 'package:app_jspecas/modules/shipping/data/models/shipping_company_model.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_company.dart';
import 'package:app_jspecas/modules/shipping/domain/repositories/shipping_company_repository.dart';

class ShippingCompanyRepositoryImpl implements ShippingCompanyRepository {
  final ShippingCompanyRemoteDataSource remoteDataSource;
  final ShippingCompanyLocalDataSource localDataSource;

  ShippingCompanyRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<ShippingCompany>>> getShippingCompanies(
      {required String searchTerm}) async {
    try {
      final remoteShippingCompanies =
          await remoteDataSource.getShippingCompanies(searchTerm: searchTerm);

      return Right(remoteShippingCompanies);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          title: e.title,
          statusCode: e.statusCode,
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
  Either<Failure, ShippingCompany?> retrieveShippingCompany() {
    try {
      final shippingCompany = localDataSource.retrieveShippingCompany();

      return Right(shippingCompany);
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
  Future<Either<Failure, void>> saveShippingCompany(
      {required ShippingCompany shippingCompany}) async {
    try {
      final savedShippingCompany = await localDataSource.saveShippingCompany(
        shippingCompany:
            ShippingCompanyModel.fromEntity(entity: shippingCompany),
      );

      if (!savedShippingCompany) {
        return Left(
          CacheFailure(
            title: 'Falha ao salvar a transportadora',
            message: 'Tente novamente mais tarde',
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
