// Package imports:
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';

abstract interface class FirebaseRepository {
  Either<Failure, FirebaseRemoteConfig> get firebaseRemoteConfig;
  Either<Failure, FirebaseFirestore> get firebaseFirestore;

  Either<Failure, Stream<RemoteConfigUpdate>> getRemoteConfigStream();
}
