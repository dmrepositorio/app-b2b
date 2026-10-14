// Package imports:
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer_lead.dart';
import 'package:app_jspecas/modules/customer/domain/repositories/customer_repository.dart';

class CreateCustomer extends UseCase<Customer, CreateCustomerParams> {
  final CustomerRepository repository;

  CreateCustomer({required this.repository});

  @override
  Future<Either<Failure, Customer>> call(CreateCustomerParams params) async {
    return await repository.createCustomer(
      customer: params.customer,
      customerLead: params.customerLead,
    );
  }
}

class CreateCustomerParams extends Equatable {
  final Customer customer;
  final CustomerLead? customerLead;

  const CreateCustomerParams({
    required this.customer,
    this.customerLead,
  });

  @override
  List<Object?> get props => [
        customer,
        customerLead,
      ];
}
