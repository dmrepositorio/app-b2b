// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';

abstract class CompanyRepository {
  Future<Either<Failure, List<Company>>> getCompanies();
  Future<Either<Failure, Company>> getCompany({required String companyId});
  Future<Either<Failure, void>> saveCompany({required Company company});
  Future<Either<Failure, void>> deleteCompany();
  Either<Failure, Company?> retrieveCompany();
}
