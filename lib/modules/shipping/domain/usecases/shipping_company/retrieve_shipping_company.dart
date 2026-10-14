// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_company.dart';
import 'package:app_jspecas/modules/shipping/domain/repositories/shipping_company_repository.dart';

class RetrieveShippingCompany extends UseCaseSync<ShippingCompany?, NoParams> {
  final ShippingCompanyRepository repository;

  RetrieveShippingCompany({required this.repository});

  @override
  Either<Failure, ShippingCompany?> call(NoParams params) {
    return repository.retrieveShippingCompany();
  }
}
