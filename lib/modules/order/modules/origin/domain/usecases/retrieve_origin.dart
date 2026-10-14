// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/modules/origin/domain/entities/origin.dart';
import 'package:app_jspecas/modules/order/modules/origin/domain/repositories/origin_repository.dart';

class RetrieveOrigin extends UseCaseSync<Origin?, NoParams> {
  final OriginRepository repository;

  RetrieveOrigin({required this.repository});

  @override
  Either<Failure, Origin?> call(NoParams params) {
    return repository.retrieveOrigin();
  }
}
