// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/product/domain/entities/part_number_history.dart';
import 'package:app_jspecas/modules/product/domain/repositories/product_repository.dart';

class GetPartNumberHistoryById
    extends UseCase<List<PartNumberHistory>, GetPartNumberHistoryByIdParams> {
  final ProductRepository repository;

  GetPartNumberHistoryById({required this.repository});

  @override
  Future<Either<Failure, List<PartNumberHistory>>> call(
      GetPartNumberHistoryByIdParams params) async {
    return await repository.getPartNumberHistoryById(
      productId: params.productId,
    );
  }
}

class GetPartNumberHistoryByIdParams {
  final String productId;

  GetPartNumberHistoryByIdParams({required this.productId});
}
