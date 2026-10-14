// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_search_history.dart';
import 'package:app_jspecas/modules/product/domain/repositories/product_repository.dart';

class UpdateSearchHistory extends UseCase<void, UpdateSearchHistoryParams> {
  final ProductRepository repository;

  UpdateSearchHistory({
    required this.repository,
  });

  @override
  Future<Either<Failure, void>> call(UpdateSearchHistoryParams params) async {
    return repository.updateSearchHistory(
      productSearchHistory: params.productSearchHistory,
    );
  }
}

class UpdateSearchHistoryParams {
  final List<ProductSearchHistory> productSearchHistory;

  UpdateSearchHistoryParams({
    required this.productSearchHistory,
  });
}
