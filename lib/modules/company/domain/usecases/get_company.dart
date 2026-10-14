// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/company/domain/repositories/company_repository.dart';

class GetCompany extends UseCase<Company, GetCompanyParams> {
  final CompanyRepository repository;

  GetCompany({required this.repository});

  @override
  Future<Either<Failure, Company>> call(GetCompanyParams params) async {
    return await repository.getCompany(companyId: params.companyId);
  }
}

class GetCompanyParams {
  final String companyId;

  GetCompanyParams({required this.companyId});
}
