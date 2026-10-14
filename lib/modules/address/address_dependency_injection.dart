// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/address/data/datasources/address_remote_datasource.dart';
import 'package:app_jspecas/modules/address/data/repositories/address_repository_impl.dart';
import 'package:app_jspecas/modules/address/domain/repositories/address_repository.dart';
import 'package:app_jspecas/modules/address/domain/usecases/create_city.dart';
import 'package:app_jspecas/modules/address/domain/usecases/create_neighborhood.dart';
import 'package:app_jspecas/modules/address/domain/usecases/create_street_address.dart';
import 'package:app_jspecas/modules/address/domain/usecases/get_address_by_postal_code.dart';
import 'package:app_jspecas/modules/address/domain/usecases/get_federal_units.dart';
import 'package:app_jspecas/modules/address/domain/usecases/get_street_address_types.dart';
import 'package:app_jspecas/modules/address/domain/usecases/search_city.dart';
import 'package:app_jspecas/modules/address/domain/usecases/search_neighborhood.dart';
import 'package:app_jspecas/modules/address/domain/usecases/search_street_address.dart';

class AddressDependencyInjection implements DependencyInjection {
  @override
  Future<void> inject() async {
    // * Repositories
    getIt.registerLazySingleton<AddressRepository>(
      () => AddressRepositoryImpl(
        addressRemoteDatasource: getIt(),
      ),
    );

    // * DataSources
    getIt.registerLazySingleton<AddressRemoteDatasource>(
      () => AddressRemoteDatasourceImpl(
        restClient: getIt(),
      ),
    );

    // * UseCases
    getIt.registerLazySingleton<CreateCity>(
      () => CreateCity(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<CreateNeighborhood>(
      () => CreateNeighborhood(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<CreateStreetAddress>(
      () => CreateStreetAddress(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetAddressByPostalCode>(
      () => GetAddressByPostalCode(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetFederalUnits>(
      () => GetFederalUnits(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<SearchCity>(
      () => SearchCity(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<SearchNeighborhood>(
      () => SearchNeighborhood(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetStreetAddressTypes>(
      () => GetStreetAddressTypes(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<SearchStreetAddress>(
      () => SearchStreetAddress(
        repository: getIt(),
      ),
    );
    // * Cubits
  }
}
