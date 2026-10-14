// Package imports:
import 'package:app_jspecas/modules/customer/domain/entities/customer_debit_finance.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer_graph_indicator.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer_indicator.dart';
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/customer/data/datasources/customer_local_datasource.dart';
import 'package:app_jspecas/modules/customer/data/datasources/customer_remote_datasource.dart';
import 'package:app_jspecas/modules/customer/data/models/customer_lead_model.dart';
import 'package:app_jspecas/modules/customer/data/models/customer_model.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer_lead.dart';
import 'package:app_jspecas/modules/customer/domain/repositories/customer_repository.dart';

class CustomerRepositoryImpl implements CustomerRepository {
  final CustomerLocalDataSource localDataSource;
  final CustomerRemoteDataSource remoteDataSource;

  CustomerRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Future<Either<Failure, Customer>> searchCustomer({
    required String customerDocument,
  }) async {
    try {
      final remoteCustomer = await remoteDataSource.getCustomer(
        customerDocument: customerDocument,
      );

      final cacheCustomerResult = await localDataSource.cacheCustomer(
        customerToCache: remoteCustomer,
      );

      if (!cacheCustomerResult) {
        return Left(CacheFailure(
          title: 'Erro Local',
          message: 'Não foi possível salvar o usuário localmente',
        ));
      }

      return Right(remoteCustomer);
    } on ServerException catch (e) {
      if (e.statusCode == 404) {
        return Left(
          CustomerNotFoundFailure(),
        );
      }

      return Left(
        ServerFailure(
          title: e.title,
          statusCode: e.statusCode,
          message: e.message,
        ),
      );
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Either<Failure, Customer?> retrieveCustomer() {
    try {
      final result = localDataSource.getCustomer();

      return Right(result);
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> deleteCustomer() async {
    try {
      final result = await localDataSource.deleteCustomer();

      if (!result) {
        return Left(
          CacheFailure(
            title: 'Erro Local',
            message: 'Não foi possível apagar o usuário',
          ),
        );
      }

      return const Right(null);
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<Customer>>> searchCustomers({
    required String searchTerm,
  }) async {
    try {
      final remoteCustomers = await remoteDataSource.getCustomers(
        searchTerm: searchTerm,
      );

      return Right(remoteCustomers);
    } on ServerException catch (e) {
      if (e.statusCode == 404) {
        return Left(
          CustomerNotFoundFailure(),
        );
      }

      return Left(
        ServerFailure(
          title: e.title,
          statusCode: e.statusCode,
          message: e.message,
        ),
      );
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> saveCustomer(
      {required Customer customer}) async {
    try {
      final result = await localDataSource.cacheCustomer(
        customerToCache: CustomerModel.fromEntity(
          customer: customer,
        ),
      );

      if (!result) {
        return Left(CacheFailure(
          title: 'Erro Local',
          message: 'Não foi possível salvar o usuário localmente',
        ));
      }

      return const Right(null);
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Customer>> createCustomer({
    required Customer customer,
    CustomerLead? customerLead,
  }) async {
    try {
      final remoteCustomer = await remoteDataSource.createCustomer(
        customer: CustomerModel.fromEntity(customer: customer),
      );

      if (customerLead != null) {
        await remoteDataSource.createCustomerLead(
          customerLead:
              CustomerLeadModel.fromEntity(customerLead: customerLead).copyWith(
            customerId: remoteCustomer.id,
          ),
        );
      }

      final cacheCustomerResult = await localDataSource.cacheCustomer(
        customerToCache: remoteCustomer,
      );

      if (!cacheCustomerResult) {
        return Left(CacheFailure(
          title: 'Erro Local',
          message: 'Não foi possível salvar o usuário localmente',
        ));
      }

      return Right(remoteCustomer);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          title: e.title,
          statusCode: e.statusCode,
          message: e.message,
        ),
      );
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Customer>> getCustomerByEmail(
      {required String email}) async {
    try {
      final remoteCustomer = await remoteDataSource.getCustomerByEmail(
        email: email,
      );

      return Right(remoteCustomer);
    } on ServerException catch (e) {
      if (e.statusCode == 404) {
        return Left(
          CustomerNotFoundFailure(),
        );
      }

      return Left(
        ServerFailure(
          title: e.title,
          statusCode: e.statusCode,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, CustomerGroupIndicators>> getCustomerIndicators({
    required String customerId,
  }) async {
    try {
      final remoteCustomers =
          await remoteDataSource.getCustomerIndicators(customerId: customerId);

      return Right(remoteCustomers);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          title: e.title,
          statusCode: e.statusCode,
          message: e.message,
        ),
      );
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, CustomerGraphIndicator>> getCustomerGraphIndicators({
    required String customerId,
  }) async {
    try {
      final remoteCustomers = await remoteDataSource.getCustomerGraphIndicators(
          customerId: customerId);

      return Right(remoteCustomers);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          title: e.title,
          statusCode: e.statusCode,
          message: e.message,
        ),
      );
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, CustomerDebitFinance>> getCustomerHasDebitFinance({
    required String customerId,
  }) async {
    try {
      final remoteCustomers = await remoteDataSource.getCustomerHasDebitFinance(
        customerId: customerId,
      );

      return Right(remoteCustomers);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          title: e.title,
          statusCode: e.statusCode,
          message: e.message,
        ),
      );
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }
}
