// Package imports:
import 'package:app_jspecas/modules/customer/domain/entities/customer_debit_finance.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer_graph_indicator.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer_indicator.dart';
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer_lead.dart';

abstract class CustomerRepository {
  Future<Either<Failure, Customer>> searchCustomer({
    required String customerDocument,
  });
  Future<Either<Failure, Customer>> createCustomer({
    required Customer customer,
    CustomerLead? customerLead,
  });

  Future<Either<Failure, List<Customer>>> searchCustomers({
    required String searchTerm,
  });

  Future<Either<Failure, Customer>> getCustomerByEmail({
    required String email,
  });

  Future<Either<Failure, void>> saveCustomer({
    required Customer customer,
  });
  Either<Failure, Customer?> retrieveCustomer();
  Future<Either<Failure, void>> deleteCustomer();

  Future<Either<Failure, CustomerGroupIndicators>> getCustomerIndicators({
    required String customerId,
  });

  Future<Either<Failure, CustomerGraphIndicator>> getCustomerGraphIndicators({
    required String customerId,
  });

  Future<Either<Failure, CustomerDebitFinance>> getCustomerHasDebitFinance({
    required String customerId,
  });
}
