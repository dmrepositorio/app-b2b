import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer_graph_indicator.dart';
import 'package:app_jspecas/modules/customer/domain/repositories/customer_repository.dart';
import 'package:dartz/dartz.dart';

class GetCustomerGraphIndicators
    extends UseCase<CustomerGraphIndicator, GetCustomerGraphIndicatorsParams> {
  final CustomerRepository repository;

  GetCustomerGraphIndicators({
    required this.repository,
  });

  @override
  Future<Either<Failure, CustomerGraphIndicator>> call(
    GetCustomerGraphIndicatorsParams params,
  ) async {
    return await repository.getCustomerGraphIndicators(
        customerId: params.customerId);
  }
}

class GetCustomerGraphIndicatorsParams {
  final String customerId;

  GetCustomerGraphIndicatorsParams({
    required this.customerId,
  });
}
