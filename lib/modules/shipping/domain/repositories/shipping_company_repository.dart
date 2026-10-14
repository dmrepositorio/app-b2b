// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_company.dart';

abstract interface class ShippingCompanyRepository {
  Future<Either<Failure, List<ShippingCompany>>> getShippingCompanies(
      {required String searchTerm});

  Future<Either<Failure, void>> saveShippingCompany({
    required ShippingCompany shippingCompany,
  });

  Either<Failure, ShippingCompany?> retrieveShippingCompany();
}
