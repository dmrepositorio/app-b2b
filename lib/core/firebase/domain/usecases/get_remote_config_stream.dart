// Package imports:
import 'package:dartz/dartz.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/core/firebase/domain/repositories/firebase_repository.dart';

class GetRemoteConfigStream
    extends UseCaseSync<Stream<RemoteConfigUpdate>, NoParams> {
  final FirebaseRepository _firebaseRepository;

  GetRemoteConfigStream({required FirebaseRepository firebaseRepository})
      : _firebaseRepository = firebaseRepository;

  @override
  Either<Failure, Stream<RemoteConfigUpdate>> call(NoParams params) {
    return _firebaseRepository.getRemoteConfigStream();
  }
}
