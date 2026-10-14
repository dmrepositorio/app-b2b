// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/negotiation.dart';

abstract class NegotiationRepository {
  Future<Either<Failure, List<Negotiation>>> getNegotiations();
  Future<Either<Failure, List<Negotiation>>> getNegotiationsByOperationType({
    required num operationTypeId,
  });
  Future<Either<Failure, Negotiation>> saveNegotiation(
      {required Negotiation negotiation});
  Either<Failure, Negotiation?> retrieveNegotiation();
}
