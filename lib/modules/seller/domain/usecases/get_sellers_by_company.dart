import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/seller/domain/entities/seller.dart';
import 'package:app_jspecas/modules/seller/domain/repositories/seller_repository.dart';
import 'package:dartz/dartz.dart';

class GetSellersByCompany
    extends UseCase<List<Seller>, GetSellersByCompanyParams> {
  final SellerRepository repository;

  GetSellersByCompany({
    required this.repository,
  });

  @override
  Future<Either<Failure, List<Seller>>> call(
      GetSellersByCompanyParams params) async {
    return await repository.getSellersByCompany(companyId: params.companyId);
  }
}

class GetSellersByCompanyParams {
  final String companyId;

  GetSellersByCompanyParams({
    required this.companyId,
  });
}
