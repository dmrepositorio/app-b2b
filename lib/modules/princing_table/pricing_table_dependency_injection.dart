// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/princing_table/data/datasources/local_pricing_table_datasource.dart';
import 'package:app_jspecas/modules/princing_table/data/datasources/remote_pricing_table_datasource.dart';
import 'package:app_jspecas/modules/princing_table/data/repositories/pricing_table_repository_impl.dart';
import 'package:app_jspecas/modules/princing_table/domain/repositories/pricing_table_repository.dart';
import 'package:app_jspecas/modules/princing_table/domain/usecases/delete_pricing_table.dart';
import 'package:app_jspecas/modules/princing_table/domain/usecases/get_cached_pricing_table.dart';
import 'package:app_jspecas/modules/princing_table/domain/usecases/get_pricing_table.dart';
import 'package:app_jspecas/modules/princing_table/domain/usecases/save_pricing_table.dart';

class PricingTableDependencyInjection extends DependencyInjection {
  @override
  Future<void> inject() async {
    //* Repositories
    getIt.registerLazySingleton<PricingTableRepository>(
        () => PricingTableRepositoryImpl(
              localDataSource: getIt(),
              remoteDataSource: getIt(),
            ));
    //* Data Sources
    getIt.registerLazySingleton<LocalPricingTableDataSource>(
      () => LocalPricingTableDataSourceImpl(
        localClient: getIt(),
      ),
    );
    getIt.registerLazySingleton<RemotePricingTableDataSource>(
      () => RemotePricingTableDataSourceImpl(
        restClient: getIt(),
      ),
    );
    //* Use Cases
    getIt.registerLazySingleton<GetCachedPricingTable>(
      () => GetCachedPricingTable(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetPricingTable>(
      () => GetPricingTable(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<SavePricingTable>(
      () => SavePricingTable(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<DeletePricingTable>(
      () => DeletePricingTable(
        repository: getIt(),
      ),
    );
    //* Cubits
  }
}
