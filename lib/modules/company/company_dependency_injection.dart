// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/company/data/datasources/company_local_datasource.dart';
import 'package:app_jspecas/modules/company/data/datasources/company_remote_datasource.dart';
import 'package:app_jspecas/modules/company/data/repositories/company_repository_impl.dart';
import 'package:app_jspecas/modules/company/domain/repositories/company_repository.dart';
import 'package:app_jspecas/modules/company/domain/usecases/delete_company.dart';
import 'package:app_jspecas/modules/company/domain/usecases/get_companies.dart';
import 'package:app_jspecas/modules/company/domain/usecases/get_company.dart';
import 'package:app_jspecas/modules/company/domain/usecases/retrieve_company.dart';
import 'package:app_jspecas/modules/company/domain/usecases/save_company.dart';
import 'package:app_jspecas/modules/company/presentation/bloc/company_selector_cubit.dart';

class CompanyDependencyInjection extends DependencyInjection {
  @override
  Future<void> inject() async {
    //* Repositories
    getIt.registerLazySingleton<CompanyRepository>(
      () => CompanyRepositoryImpl(
        localDataSource: getIt(),
        remoteDataSource: getIt(),
      ),
    );
    //* DataSources
    getIt.registerLazySingleton<CompanyLocalDataSource>(
      () => CompanyLocalDataSourceImpl(
        localClient: getIt(),
      ),
    );
    getIt.registerLazySingleton<CompanyRemoteDataSource>(
      () => CompanyRemoteDataSourceImpl(
        restClient: getIt(),
      ),
    );
    //* UseCases
    getIt.registerLazySingleton<GetCompanies>(
      () => GetCompanies(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetCompany>(
      () => GetCompany(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<RetrieveCompany>(
      () => RetrieveCompany(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<SaveCompany>(
      () => SaveCompany(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<DeleteCompany>(
      () => DeleteCompany(
        repository: getIt(),
      ),
    );
    //* Cubits
    getIt.registerSingleton<CompanySelectorCubit>(
      CompanySelectorCubit(
        getCompanies: getIt(),
        saveCompany: getIt(),
        deleteCompany: getIt(),
        getPricingTable: getIt(),
        savePricingTable: getIt(),
        retrieveCompany: getIt(),
        getUser: getIt(),
        retrieveActiveOrder: getIt(),
        searchController: TextEditingController(),
      ),
    );
  }
}
