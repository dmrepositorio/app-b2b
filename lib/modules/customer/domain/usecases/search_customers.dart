// Package imports:
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/customer/domain/repositories/customer_repository.dart';

class SearchCustomers extends UseCase<List<Customer>, SearchCustomersParams> {
  final CustomerRepository repository;

  SearchCustomers({required this.repository});

  @override
  Future<Either<Failure, List<Customer>>> call(
      SearchCustomersParams params) async {
    return await repository.searchCustomers(
      searchTerm: params.searchTerm,
    );
  }
}

class SearchCustomersParams extends Equatable {
  final String searchTerm;

  const SearchCustomersParams({
    required this.searchTerm,
  });

  @override
  List<Object?> get props => [searchTerm];
}
