// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/negotiation.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/repositories/negotiation_repository.dart';

class GetNegotiations extends UseCase<List<Negotiation>, NoParams> {
  final NegotiationRepository repository;

  GetNegotiations({required this.repository});

  @override
  Future<Either<Failure, List<Negotiation>>> call(NoParams params) async {
    return await repository.getNegotiations();
  }
}
