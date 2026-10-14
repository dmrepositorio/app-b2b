// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/company/domain/repositories/company_repository.dart';

class SaveCompany extends UseCase<void, SaveCompanyParams> {
  final CompanyRepository repository;

  SaveCompany({required this.repository});

  @override
  Future<Either<Failure, void>> call(SaveCompanyParams params) async {
    return await repository.saveCompany(company: params.company);
  }
}

class SaveCompanyParams {
  final Company company;

  SaveCompanyParams({required this.company});
}
