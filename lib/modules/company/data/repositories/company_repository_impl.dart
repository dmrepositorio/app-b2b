// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/company/data/datasources/company_local_datasource.dart';
import 'package:app_jspecas/modules/company/data/datasources/company_remote_datasource.dart';
import 'package:app_jspecas/modules/company/data/models/company_model.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/company/domain/repositories/company_repository.dart';

class CompanyRepositoryImpl implements CompanyRepository {
  final CompanyLocalDataSource localDataSource;
  final CompanyRemoteDataSource remoteDataSource;

  CompanyRepositoryImpl(
      {required this.localDataSource, required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Company>>> getCompanies() async {
    try {
      final remoteCompanies = await remoteDataSource.getCompanies();

      return Right(remoteCompanies);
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

  @override
  Future<Either<Failure, Company>> getCompany(
      {required String companyId}) async {
    try {
      final remoteCompany =
          await remoteDataSource.getCompany(companyId: companyId);

      return Right(remoteCompany);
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

  @override
  Either<Failure, Company?> retrieveCompany() {
    try {
      final company = localDataSource.getCompany();

      return Right(company);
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
  Future<Either<Failure, void>> saveCompany({required Company company}) async {
    try {
      final saveCompanyResult = await localDataSource.saveCompany(
        company: CompanyModel.fromEntity(company: company),
      );

      if (!saveCompanyResult) {
        return Left(
          CacheFailure(
              title: 'Erro ao salvar empresa',
              message: 'Nenhuma empresa foi salva'),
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
  Future<Either<Failure, void>> deleteCompany() async {
    try {
      final deleteCompanyResult = await localDataSource.deleteCompany();

      if (!deleteCompanyResult) {
        return Left(
          CacheFailure(
              title: 'Erro ao apagar empresa',
              message: 'Nenhuma empresa foi apagada'),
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
