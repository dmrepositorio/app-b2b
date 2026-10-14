import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/seller/data/datasources/seller_remote_datasource.dart';
import 'package:app_jspecas/modules/seller/data/repositories/seller_repository_impl.dart';
import 'package:app_jspecas/modules/seller/domain/repositories/seller_repository.dart';
import 'package:app_jspecas/modules/seller/domain/usecases/get_sellers_by_company.dart';

class SellerDependencyInjection implements DependencyInjection {
  @override
  Future<void> inject() async {
    // * Repositories

    getIt.registerLazySingleton<SellerRepository>(
      () => SellerRepositoryImpl(
        sellerRemoteDatasource: getIt(),
      ),
    );

    // * DataSources
    getIt.registerLazySingleton<SellerRemoteDatasource>(
      () => SellerRemoteDatasourceImpl(
        restClient: getIt(),
      ),
    );

    // * UseCases
    getIt.registerLazySingleton<GetSellersByCompany>(
      () => GetSellersByCompany(
        repository: getIt(),
      ),
    );

    // * Cubits
  }
}
