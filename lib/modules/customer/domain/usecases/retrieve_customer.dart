// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/customer/domain/repositories/customer_repository.dart';

class RetrieveCustomer extends UseCaseSync<Customer?, NoParams> {
  final CustomerRepository repository;

  RetrieveCustomer({required this.repository});

  @override
  Either<Failure, Customer?> call(NoParams params) {
    return repository.retrieveCustomer();
  }
}
