// Flutter imports:
import 'package:app_jspecas/modules/customer/domain/usecases/get_customer_by_email.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/get_customer_debit_finance.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/get_customer_graph_indicators.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/get_customer_indicators.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:carousel_slider/carousel_slider.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/customer/data/datasources/customer_local_datasource.dart';
import 'package:app_jspecas/modules/customer/data/datasources/customer_remote_datasource.dart';
import 'package:app_jspecas/modules/customer/data/repositories/customer_repository_impl.dart';
import 'package:app_jspecas/modules/customer/domain/repositories/customer_repository.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/create_customer.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/delete_customer.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/retrieve_customer.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/save_customer.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/search_customer.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/search_customers.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_cubit.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_selector/customer_selector_cubit.dart';

class CustomerDependencyInjection extends DependencyInjection {
  @override
  Future<void> inject() async {
    //* Repositories
    getIt.registerLazySingleton<CustomerRepository>(
      () => CustomerRepositoryImpl(
        localDataSource: getIt(),
        remoteDataSource: getIt(),
      ),
    );
    //* DataSources
    getIt.registerLazySingleton<CustomerRemoteDataSource>(
      () => CustomerRemoteDataSourceImpl(
        restClient: getIt(),
      ),
    );

    getIt.registerLazySingleton<CustomerLocalDataSource>(
      () => CustomerLocalDataSourceImpl(
        localClient: getIt(),
      ),
    );
    //* UseCases
    getIt.registerLazySingleton<RetrieveCustomer>(
      () => RetrieveCustomer(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<SearchCustomer>(
      () => SearchCustomer(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<CreateCustomer>(
      () => CreateCustomer(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<SearchCustomers>(
      () => SearchCustomers(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetCustomerByEmail>(
      () => GetCustomerByEmail(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<DeleteCustomer>(
      () => DeleteCustomer(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<SaveCustomer>(
      () => SaveCustomer(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetCustomerIndicators>(
      () => GetCustomerIndicators(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetCustomerGraphIndicators>(
      () => GetCustomerGraphIndicators(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetCustomerDebitFinance>(
      () => GetCustomerDebitFinance(
        repository: getIt(),
      ),
    );
    //* Cubits
    getIt.registerLazySingleton<CustomerSelectorCubit>(
      () => CustomerSelectorCubit(
        searchCustomer: getIt(),
        searchCustomers: getIt(),
        retrieveCustomer: getIt(),
        deleteCustomer: getIt(),
        saveCustomer: getIt(),
        getShippingOptions: getIt(),
        saveShippingOption: getIt(),
        retrieveShippingOption: getIt(),
        deleteShippingOption: getIt(),
        getPricingTable: getIt(),
        savePricingTable: getIt(),
        deletePricingTable: getIt(),
        getUser: getIt(),
        customerDocumentController: TextEditingController(),
        formKey: GlobalKey<FormState>(),
      ),
    );

    getIt.registerLazySingleton<CustomerCreatorCubit>(
      () => CustomerCreatorCubit(
        searchCustomer: getIt(),
        deleteCustomer: getIt(),
        createCustomer: getIt(),
        createCity: getIt(),
        createNeighborhood: getIt(),
        createStreetAddress: getIt(),
        getAddressByPostalCode: getIt(),
        getFederalUnits: getIt(),
        searchCity: getIt(),
        searchNeighborhood: getIt(),
        searchStreetAddress: getIt(),
        getStreetAddressTypes: getIt(),
        getUser: getIt(),
        retrieveCompany: getIt(),
        userExists: getIt(),
        getSellersByCompany: getIt(),
        documentFormKey: GlobalKey<FormState>(),
        detailsFormKey: GlobalKey<FormState>(),
        postalCodeFormKey: GlobalKey<FormState>(),
        addressFormKey: GlobalKey<FormState>(),
        complementFormKey: GlobalKey<FormState>(),
        carouselController: CarouselSliderController(),
        documentController: TextEditingController(),
        searchController: TextEditingController(),
        postalCodeController: TextEditingController(),
        nameController: TextEditingController(),
        emailController: TextEditingController(),
        phoneController: TextEditingController(),
        sellerController: TextEditingController(),
      ),
    );
  }
}
