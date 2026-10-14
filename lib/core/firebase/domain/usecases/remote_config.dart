// Package imports:
import 'package:dartz/dartz.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/core/firebase/domain/repositories/firebase_repository.dart';

class RemoteConfig extends UseCaseSync<FirebaseRemoteConfig, NoParams> {
  final FirebaseRepository _firebaseRepository;

  RemoteConfig({required FirebaseRepository firebaseRepository})
      : _firebaseRepository = firebaseRepository;

  @override
  Either<Failure, FirebaseRemoteConfig> call(NoParams params) {
    return _firebaseRepository.firebaseRemoteConfig;
  }
}
