// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/shipping/data/datasources/shipping_company/shipping_company_local_datasource.dart';
import 'package:app_jspecas/modules/shipping/data/datasources/shipping_company/shipping_company_remote_datasource.dart';
import 'package:app_jspecas/modules/shipping/data/datasources/shipping_option/shipping_option_local_datasource.dart';
import 'package:app_jspecas/modules/shipping/data/datasources/shipping_option/shipping_option_remote_datasource.dart';
import 'package:app_jspecas/modules/shipping/data/datasources/shipping_type/shipping_type_remove_datasource.dart';
import 'package:app_jspecas/modules/shipping/data/repositories/shipping_company_repository_impl.dart';
import 'package:app_jspecas/modules/shipping/data/repositories/shipping_option_repository_impl.dart';
import 'package:app_jspecas/modules/shipping/data/repositories/shipping_type_repository_impl.dart';
import 'package:app_jspecas/modules/shipping/domain/repositories/shipping_company_repository.dart';
import 'package:app_jspecas/modules/shipping/domain/repositories/shipping_option_repository.dart';
import 'package:app_jspecas/modules/shipping/domain/repositories/shipping_type_repository.dart';
import 'package:app_jspecas/modules/shipping/domain/usecases/shipping_company/get_shipping_companies.dart';
import 'package:app_jspecas/modules/shipping/domain/usecases/shipping_company/retrieve_shipping_company.dart';
import 'package:app_jspecas/modules/shipping/domain/usecases/shipping_company/save_company.dart';
import 'package:app_jspecas/modules/shipping/domain/usecases/shipping_option/delete_shipping_option.dart';
import 'package:app_jspecas/modules/shipping/domain/usecases/shipping_option/get_shipping_options.dart';
import 'package:app_jspecas/modules/shipping/domain/usecases/shipping_option/retrieve_shipping_option.dart';
import 'package:app_jspecas/modules/shipping/domain/usecases/shipping_option/save_shipping_option.dart';
import 'package:app_jspecas/modules/shipping/domain/usecases/shipping_type/get_shipping_types.dart';

class ShippingDependencyInjection extends DependencyInjection {
  @override
  Future<void> inject() async {
    //* Repositories
    getIt.registerLazySingleton<ShippingOptionRepository>(
      () => ShippingOptionRepositoryImpl(
        localDataSource: getIt(),
        remoteDataSource: getIt(),
      ),
    );
    getIt.registerLazySingleton<ShippingCompanyRepository>(
      () => ShippingCompanyRepositoryImpl(
        localDataSource: getIt(),
        remoteDataSource: getIt(),
      ),
    );
    getIt.registerLazySingleton<ShippingTypeRepository>(
      () => ShippingTypeRepositoryImpl(
        remoteDataSource: getIt(),
      ),
    );
    //* DataSources
    getIt.registerLazySingleton<ShippingOptionLocalDataSource>(
      () => ShippingOptionLocalDataSourceImpl(
        localClient: getIt(),
      ),
    );
    getIt.registerLazySingleton<ShippingOptionRemoteDataSource>(
      () => ShippingOptionRemoteDataSourceImpl(
        restClient: getIt(),
      ),
    );
    getIt.registerLazySingleton<ShippingCompanyLocalDataSource>(
      () => ShippingCompanyLocalDataSourceImpl(
        localClient: getIt(),
      ),
    );
    getIt.registerLazySingleton<ShippingCompanyRemoteDataSource>(
      () => ShippingCompanyRemoteDataSourceImpl(
        restClient: getIt(),
      ),
    );
    getIt.registerLazySingleton<ShippingTypeRemoteDataSource>(
      () => ShippingTypeRemoteDataSourceImpl(
        restClient: getIt(),
      ),
    );
    //* UseCases
    getIt.registerLazySingleton<GetShippingOptions>(
      () => GetShippingOptions(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<RetrieveShippingOption>(
      () => RetrieveShippingOption(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<SaveShippingOption>(
      () => SaveShippingOption(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<DeleteShippingOption>(
      () => DeleteShippingOption(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetShippingCompanies>(
      () => GetShippingCompanies(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<RetrieveShippingCompany>(
      () => RetrieveShippingCompany(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<SaveShippingCompany>(
      () => SaveShippingCompany(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetShippingTypes>(
      () => GetShippingTypes(
        repository: getIt(),
      ),
    );
    //* Cubits
  }
}
