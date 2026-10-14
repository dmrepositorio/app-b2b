// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/product/domain/repositories/product_repository.dart';

class GetProductById extends UseCase<Product?, GetProductByIdParams> {
  final ProductRepository repository;

  GetProductById({
    required this.repository,
  });

  @override
  Future<Either<Failure, Product?>> call(GetProductByIdParams params) async {
    return await repository.getProductById(
      productId: params.productId,
      productOrigin: params.origin,
    );
  }
}

class GetProductByIdParams {
  final String productId;
  final ProductOrigin origin;

  GetProductByIdParams({
    required this.productId,
    required this.origin,
  });
}
