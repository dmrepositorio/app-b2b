// Package imports:
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';

abstract interface class FirebaseDataSource {
  FirebaseRemoteConfig get firebaseRemoteConfig;
  FirebaseFirestore get firebaseFirestore;
  Stream<RemoteConfigUpdate> getRemoteConfigStream();
}

class FirebaseDataSourceImpl implements FirebaseDataSource {
  final FirebaseRemoteConfig remoteConfig;
  final FirebaseFirestore firestore;

  FirebaseDataSourceImpl({required this.remoteConfig, required this.firestore});

  @override
  FirebaseRemoteConfig get firebaseRemoteConfig => remoteConfig;

  @override
  FirebaseFirestore get firebaseFirestore => firestore;

  @override
  Stream<RemoteConfigUpdate> getRemoteConfigStream() {
    return remoteConfig.onConfigUpdated;
  }
}
