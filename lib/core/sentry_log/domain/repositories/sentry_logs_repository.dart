// Package imports:
import 'package:app_jspecas/modules/auth/domain/entities/user.dart';
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';

abstract interface class SentryLogsRepository {
  Future<Either<Failure, void>> setUser({required User? user});
}
