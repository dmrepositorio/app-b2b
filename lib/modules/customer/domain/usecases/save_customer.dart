// Package imports:
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/customer/domain/repositories/customer_repository.dart';

class SaveCustomer extends UseCase<void, SaveCustomerParams> {
  final CustomerRepository repository;

  SaveCustomer({required this.repository});

  @override
  Future<Either<Failure, void>> call(SaveCustomerParams params) async {
    return await repository.saveCustomer(
      customer: params.customer,
    );
  }
}

class SaveCustomerParams extends Equatable {
  final Customer customer;

  const SaveCustomerParams({
    required this.customer,
  });

  @override
  List<Object?> get props => [customer];
}
