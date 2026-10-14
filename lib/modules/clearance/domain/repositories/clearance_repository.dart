// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/clearance/domain/entities/clearance.dart';

abstract interface class ClearanceRepository {
  Future<Either<Failure, List<Clearance>>> getClearancesByOrderId({
    required num orderId,
  });
}
