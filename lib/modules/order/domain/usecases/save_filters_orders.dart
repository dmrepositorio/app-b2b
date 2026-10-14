// Package imports:
import 'package:app_jspecas/modules/order/domain/entities/order_filters.dart';
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';

class SaveFilters extends UseCase<void, SaveFiltersOrdersParams> {
  SaveFilters({required this.repository});

  final OrderRepository repository;

  @override
  Future<Either<Failure, void>> call(SaveFiltersOrdersParams params) async {
    return await repository.saveFilters(
      filters: params.filters,
    );
  }
}

class SaveFiltersOrdersParams {
  final OrderFilters filters;

  SaveFiltersOrdersParams({
    required this.filters,
  });
}
