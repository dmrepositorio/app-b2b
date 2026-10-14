// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/negotiation.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/repositories/negotiation_repository.dart';

class RetrieveNegotiation extends UseCaseSync<Negotiation?, NoParams> {
  final NegotiationRepository repository;
  RetrieveNegotiation({required this.repository});

  @override
  Either<Failure, Negotiation?> call(NoParams params) {
    return repository.retrieveNegotiation();
  }
}
