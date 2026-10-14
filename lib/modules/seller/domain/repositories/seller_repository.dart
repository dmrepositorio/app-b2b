import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/seller/domain/entities/seller.dart';
import 'package:dartz/dartz.dart';

abstract interface class SellerRepository {
  Future<Either<Failure, List<Seller>>> getSellersByCompany({
    required String companyId,
  });
}
