// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/company/domain/repositories/company_repository.dart';

class RetrieveCompany extends UseCaseSync<Company?, NoParams> {
  final CompanyRepository repository;

  RetrieveCompany({required this.repository});

  @override
  Either<Failure, Company?> call(NoParams params) {
    return repository.retrieveCompany();
  }
}
