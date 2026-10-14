// Package imports:
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/customer/domain/repositories/customer_repository.dart';

class SearchCustomer extends UseCase<Customer, SearchCustomerParams> {
  final CustomerRepository repository;

  SearchCustomer({required this.repository});

  @override
  Future<Either<Failure, Customer>> call(SearchCustomerParams params) async {
    return await repository.searchCustomer(
      customerDocument: params.customerDocument,
    );
  }
}

class SearchCustomerParams extends Equatable {
  final String customerDocument;

  const SearchCustomerParams({
    required this.customerDocument,
  });

  @override
  List<Object?> get props => [customerDocument];
}
