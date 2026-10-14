// Package imports:
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/core/firebase/data/datasources/firebase_datasource.dart';
import 'package:app_jspecas/core/firebase/domain/repositories/firebase_repository.dart';

class FirebaseRepositoryImpl implements FirebaseRepository {
  final FirebaseDataSource firebaseDataSource;

  FirebaseRepositoryImpl({required this.firebaseDataSource});

  @override
  Either<Failure, FirebaseRemoteConfig> get firebaseRemoteConfig {
    try {
      return Right(firebaseDataSource.firebaseRemoteConfig);
    } catch (e) {
      return Left(
        FirebaseFailure(
          title: 'Erro ao buscar configurações',
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Either<Failure, Stream<RemoteConfigUpdate>> getRemoteConfigStream() {
    try {
      return Right(firebaseDataSource.getRemoteConfigStream());
    } catch (e) {
      return Left(
        FirebaseFailure(
          title: 'Erro ao buscar configurações',
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Either<Failure, FirebaseFirestore> get firebaseFirestore {
    try {
      return Right(firebaseDataSource.firebaseFirestore);
    } catch (e) {
      return Left(
        FirebaseFailure(
          title: 'Erro ao buscar banco de dados',
          message: e.toString(),
        ),
      );
    }
  }
}
