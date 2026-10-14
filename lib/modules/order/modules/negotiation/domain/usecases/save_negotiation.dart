// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/negotiation.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/repositories/negotiation_repository.dart';

class SaveNegotiation extends UseCase<void, SaveNegotiationParams> {
  final NegotiationRepository repository;

  SaveNegotiation({required this.repository});

  @override
  Future<Either<Failure, void>> call(SaveNegotiationParams params) async {
    return await repository.saveNegotiation(negotiation: params.negotiation);
  }
}

class SaveNegotiationParams {
  final Negotiation negotiation;

  SaveNegotiationParams({
    required this.negotiation,
  });
}
