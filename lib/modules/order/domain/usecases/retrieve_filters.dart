import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/data/models/order_filters_model.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';
import 'package:dartz/dartz.dart';

class RetrieveFilters extends UseCaseSync<OrderFiltersModel, NoParams> {
  RetrieveFilters({required this.repository});

  final OrderRepository repository;

  @override
  Either<Failure, OrderFiltersModel> call(NoParams params) {
    return repository.retrieveFilters();
  }
}
