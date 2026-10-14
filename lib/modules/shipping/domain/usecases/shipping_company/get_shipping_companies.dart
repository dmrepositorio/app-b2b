// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_company.dart';
import 'package:app_jspecas/modules/shipping/domain/repositories/shipping_company_repository.dart';

class GetShippingCompanies
    extends UseCase<List<ShippingCompany>, GetShippingCompaniesParams> {
  final ShippingCompanyRepository repository;

  GetShippingCompanies({required this.repository});

  @override
  Future<Either<Failure, List<ShippingCompany>>> call(
      GetShippingCompaniesParams params) async {
    return await repository.getShippingCompanies(searchTerm: params.searchTerm);
  }
}

class GetShippingCompaniesParams {
  final String searchTerm;

  GetShippingCompaniesParams({required this.searchTerm});
}
