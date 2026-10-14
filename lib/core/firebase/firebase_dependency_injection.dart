// Package imports:
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/firebase/data/datasources/firebase_datasource.dart';
import 'package:app_jspecas/core/firebase/data/repositories/firebase_repository_impl.dart';
import 'package:app_jspecas/core/firebase/domain/repositories/firebase_repository.dart';
import 'package:app_jspecas/core/firebase/domain/usecases/get_remote_config_stream.dart';
import 'package:app_jspecas/core/firebase/domain/usecases/remote_config.dart';

class FirebaseDependencyInjection implements DependencyInjection {
  @override
  Future<void> inject() async {
    FirebaseRemoteConfig remoteConfig = FirebaseRemoteConfig.instance;

    FirebaseFirestore firestore = FirebaseFirestore.instance;

    await remoteConfig.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: Duration.zero,
      ),
    );

    try {
      await remoteConfig.fetchAndActivate();
    } catch (e) {
      log('Error on fetchAndActivate: $e');
    }

    // * Repositories
    getIt.registerLazySingleton<FirebaseRepository>(
      () => FirebaseRepositoryImpl(
        firebaseDataSource: getIt(),
      ),
    );
    // * DataSources
    getIt.registerLazySingleton<FirebaseDataSource>(
      () => FirebaseDataSourceImpl(
        remoteConfig: remoteConfig,
        firestore: firestore,
      ),
    );
    // * UseCases
    getIt.registerLazySingleton<RemoteConfig>(
      () => RemoteConfig(
        firebaseRepository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetRemoteConfigStream>(
      () => GetRemoteConfigStream(
        firebaseRepository: getIt(),
      ),
    );
    // * Cubits
  }
}
