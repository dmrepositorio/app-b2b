// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_search_history.dart';
import 'package:app_jspecas/modules/product/domain/repositories/product_repository.dart';

class RetrieveSearchHistory
    extends UseCaseSync<List<ProductSearchHistory>?, NoParams> {
  final ProductRepository repository;

  RetrieveSearchHistory({
    required this.repository,
  });

  @override
  Either<Failure, List<ProductSearchHistory>?> call(NoParams params) {
    return repository.retrieveSearchHistory();
  }
}
