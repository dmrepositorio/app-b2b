// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:app_jspecas/core/presentation/bloc/theme/theme_cubit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:dio/dio.dart';
import 'package:encrypt_shared_preferences/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

// Project imports:
import 'package:app_jspecas/core/config/dio/interceptors/authorization_header_interceptor.dart';
import 'package:app_jspecas/core/config/dio/interceptors/session_expired_interceptor.dart';
import 'package:url_strategy/url_strategy.dart';

// Project imports:
import 'package:app_jspecas/core/config/data/datasources/base_config_local_datasource.dart';
import 'package:app_jspecas/core/config/data/repositories/base_config_repository_impl.dart';
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/config/dio/dio_configs.dart';
import 'package:app_jspecas/core/config/domain/repositories/base_config_repository.dart';
import 'package:app_jspecas/core/config/domain/usecases/get_base_config.dart';
import 'package:app_jspecas/core/config/domain/usecases/set_first_access.dart';
import 'package:app_jspecas/core/config/environment_config.dart';
import 'package:app_jspecas/core/data/datasources/local_client.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/routes/app_router.dart';

class BaseHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

class CoreDependencyInjection implements DependencyInjection {
  @override
  Future<void> inject() async {
    //* Environment
    final packageInfo = await PackageInfo.fromPlatform();

    getIt.registerSingleton<PackageInfo>(packageInfo);
    getIt.registerSingleton<EnvironmentConfig>(EnvironmentConfig.init());

    await EncryptedSharedPreferences.initialize(
        getIt<EnvironmentConfig>().appSecret);
    final encryptedSharedPreferences = EncryptedSharedPreferences.getInstance();

    getIt.registerLazySingleton<GoRouter>(
      () => AppRouter.getRouter(),
    );

    final dio = Dio(DioOptions().baseOptions)
      ..interceptors.addAll([
        if (kDebugMode)
          PrettyDioLogger(
            requestHeader: true,
            requestBody: true,
            responseBody: true,
            responseHeader: false,
            error: true,
            compact: false,
            maxWidth: 90,
          ),
        // Anexa o `Authorization: Bearer` em toda chamada. A API exige sessão
        // nas rotas de catálogo, clientes, pedidos, agenda, check-in e
        // cadastro de visita — sem isto elas respondem 401.
        AuthorizationHeaderInterceptor(),
        SessionExpiredInterceptor(),
        //TODO: interceptor desativado
        // RefreshTokenInterceptor(),
      ]);

    //TODO: Remove this line when the certificate is valid
    HttpOverrides.global = BaseHttpOverrides();

    setPathUrlStrategy();
    GoRouter.optionURLReflectsImperativeAPIs = true;

    //* Core

    getIt.registerLazySingleton<RestClient>(
      () => RestClientImpl(
        client: dio,
      ),
    );

    getIt.registerLazySingleton<LocalClient>(
      () => LocalClientImpl(
        sharedPreferences: encryptedSharedPreferences,
      ),
    );

    //* External

    // getIt.registerSingleton<SharedPreferences>(sharedPreferences);
    getIt.registerSingleton<EncryptedSharedPreferences>(
        encryptedSharedPreferences);
    getIt.registerSingleton<Dio>(dio);

    //* Repositories
    getIt.registerLazySingleton<BaseConfigRepository>(
      () => BaseConfigRepositoryImpl(
        baseConfigLocalDataSource: getIt(),
      ),
    );

    //* DataSources
    getIt.registerLazySingleton<BaseConfigLocalDataSource>(
      () => BaseConfigLocalDataSourceImpl(
        localClient: getIt(),
      ),
    );

    //* UseCases
    getIt.registerLazySingleton<GetBaseConfig>(
      () => GetBaseConfig(
        repository: getIt(),
      ),
    );

    getIt.registerLazySingleton<SetFirstAccess>(
      () => SetFirstAccess(
        repository: getIt(),
      ),
    );

    //* Cubits
    getIt.registerFactory<FocusNode>(
      () => FocusNode(),
    );

    getIt.registerSingleton<OverlayPortalController>(
      OverlayPortalController(),
    );

    getIt.registerLazySingleton<ThemeCubit>(
      () => ThemeCubit(
        retrieveUserPreferences: getIt(),
        updateUserPreferences: getIt(),
      ),
    );
  }
}
