import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer_debit_finance.dart';
import 'package:app_jspecas/modules/customer/domain/repositories/customer_repository.dart';
import 'package:dartz/dartz.dart';

class GetCustomerDebitFinance
    extends UseCase<CustomerDebitFinance, GetCustomerDebitFinanceParams> {
  final CustomerRepository repository;

  GetCustomerDebitFinance({
    required this.repository,
  });

  @override
  Future<Either<Failure, CustomerDebitFinance>> call(
    GetCustomerDebitFinanceParams params,
  ) async {
    return await repository.getCustomerHasDebitFinance(
        customerId: params.customerId);
  }
}

class GetCustomerDebitFinanceParams {
  final String customerId;

  GetCustomerDebitFinanceParams({
    required this.customerId,
  });
}
