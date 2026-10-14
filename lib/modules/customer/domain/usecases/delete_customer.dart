// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/customer/domain/repositories/customer_repository.dart';

class DeleteCustomer extends UseCase<void, NoParams> {
  final CustomerRepository repository;

  DeleteCustomer({required this.repository});

  @override
  Future<Either<Failure, void>> call(NoParams params) {
    return repository.deleteCustomer();
  }
}
