import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer_indicator.dart';
import 'package:app_jspecas/modules/customer/domain/repositories/customer_repository.dart';
import 'package:dartz/dartz.dart';

class GetCustomerIndicators
    extends UseCase<CustomerGroupIndicators, GetCustomerIndicatorsParams> {
  final CustomerRepository repository;

  GetCustomerIndicators({
    required this.repository,
  });

  @override
  Future<Either<Failure, CustomerGroupIndicators>> call(
    GetCustomerIndicatorsParams params,
  ) async {
    return await repository.getCustomerIndicators(
        customerId: params.customerId);
  }
}

class GetCustomerIndicatorsParams {
  final String customerId;

  GetCustomerIndicatorsParams({
    required this.customerId,
  });
}
