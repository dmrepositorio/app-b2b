// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/company/domain/repositories/company_repository.dart';

class DeleteCompany extends UseCase<void, NoParams> {
  final CompanyRepository repository;

  DeleteCompany({required this.repository});

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.deleteCompany();
  }
}
