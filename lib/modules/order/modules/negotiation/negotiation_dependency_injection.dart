// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/data/datasources/negotiation_local_datasource.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/data/datasources/negotiation_remote_datasource.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/data/repositories/negotiation_repository_impl.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/repositories/negotiation_repository.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/usecases/get_negotiations.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/usecases/get_negotiations_by_operation_type.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/usecases/retrieve_negotiation.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/usecases/save_negotiation.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/presentation/bloc/negotiation_cubit.dart';
import 'package:flutter/material.dart';

class NegotiationDependencyInjection extends DependencyInjection {
  @override
  Future<void> inject() async {
    // * Repositories
    getIt.registerFactory<NegotiationRepository>(
      () => NegotiationRepositoryImpl(
        remoteDataSource: getIt(),
        localDataSource: getIt(),
      ),
    );
    // * DataSources
    getIt.registerLazySingleton<NegotiationRemoteDataSource>(
      () => NegotiationRemoteDataSourceImpl(
        restClient: getIt(),
      ),
    );
    getIt.registerLazySingleton<NegotiationLocalDataSource>(
      () => NegotiationLocalDataSourceImpl(
        localClient: getIt(),
      ),
    );
    // * UseCases
    getIt.registerLazySingleton<GetNegotiations>(
      () => GetNegotiations(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetNegotiationsByOperationType>(
      () => GetNegotiationsByOperationType(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<RetrieveNegotiation>(
      () => RetrieveNegotiation(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<SaveNegotiation>(
      () => SaveNegotiation(
        repository: getIt(),
      ),
    );
    // * Cubits
    getIt.registerLazySingleton(
      () => NegotiationCubit(
        getNegotiationsByOperationType: getIt(),
        retrieveActiveOrder: getIt(),
        saveActiveOrder: getIt(),
        remoteConfig: getIt(),
        updateOrderNegotiationType: getIt(),
        negotiationTableKey: GlobalKey<PaginatedDataTableState>(),
      ),
    );
  }
}
