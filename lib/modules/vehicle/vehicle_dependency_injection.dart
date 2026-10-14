import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/vehicle/data/datasources/vehicle_remote_datasource.dart';
import 'package:app_jspecas/modules/vehicle/data/repositories/vehicle_repository_impl.dart';
import 'package:app_jspecas/modules/vehicle/domain/repositories/vehicle_repository.dart';
import 'package:app_jspecas/modules/vehicle/domain/usecases/get_vehicle_brands.dart';
import 'package:app_jspecas/modules/vehicle/domain/usecases/get_vehicle_lines.dart';
import 'package:app_jspecas/modules/vehicle/domain/usecases/get_vehicle_models.dart';
import 'package:app_jspecas/modules/vehicle/domain/usecases/get_vehicle_names.dart';
import 'package:app_jspecas/modules/vehicle/domain/usecases/get_vehicle_years.dart';

class VehicleDependencyInjection implements DependencyInjection {
  @override
  Future<void> inject() async {
    // * Repositories
    getIt.registerLazySingleton<VehicleRepository>(
      () => VehicleRepositoryImpl(
        vehicleRemoteDatasource: getIt(),
      ),
    );
    // * DataSources
    getIt.registerLazySingleton<VehicleRemoteDatasource>(
      () => VehicleRemoteDatasourceImpl(
        restClient: getIt(),
      ),
    );
    // * UseCases
    getIt.registerLazySingleton<GetVehicleLines>(
      () => GetVehicleLines(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetVehicleBrands>(
      () => GetVehicleBrands(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetVehicleNames>(
      () => GetVehicleNames(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetVehicleModels>(
      () => GetVehicleModels(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetVehicleYears>(
      () => GetVehicleYears(
        repository: getIt(),
      ),
    );
    // * Cubits
  }
}
