// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_company.dart';
import 'package:app_jspecas/modules/shipping/domain/repositories/shipping_company_repository.dart';

class SaveShippingCompany extends UseCase<void, SaveShippingCompanyParams> {
  final ShippingCompanyRepository repository;

  SaveShippingCompany({required this.repository});

  @override
  Future<Either<Failure, void>> call(SaveShippingCompanyParams params) async {
    return await repository.saveShippingCompany(
        shippingCompany: params.shippingCompany);
  }
}

class SaveShippingCompanyParams {
  final ShippingCompany shippingCompany;

  SaveShippingCompanyParams({required this.shippingCompany});
}
