// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/company/domain/repositories/company_repository.dart';

class GetCompanies extends UseCase<List<Company>, NoParams> {
  final CompanyRepository repository;

  GetCompanies({required this.repository});

  @override
  Future<Either<Failure, List<Company>>> call(NoParams params) async {
    return await repository.getCompanies();
  }
}
