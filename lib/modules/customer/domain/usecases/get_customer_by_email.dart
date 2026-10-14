import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/customer/domain/repositories/customer_repository.dart';
import 'package:dartz/dartz.dart';

class GetCustomerByEmail extends UseCase<Customer, GetCustomerByEmailParams> {
  final CustomerRepository repository;

  GetCustomerByEmail({
    required this.repository,
  });

  @override
  Future<Either<Failure, Customer>> call(GetCustomerByEmailParams params) {
    return repository.getCustomerByEmail(
      email: params.email,
    );
  }
}

class GetCustomerByEmailParams {
  final String email;

  GetCustomerByEmailParams({
    required this.email,
  });
}
