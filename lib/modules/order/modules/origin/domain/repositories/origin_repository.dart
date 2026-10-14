// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/modules/origin/domain/entities/origin.dart';

abstract class OriginRepository {
  Future<Either<Failure, List<Origin>>> getOrigins();
  Future<Either<Failure, void>> saveOrigin({required Origin origin});
  Either<Failure, Origin?> retrieveOrigin();
}
