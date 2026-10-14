// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/modules/origin/domain/entities/origin.dart';
import 'package:app_jspecas/modules/order/modules/origin/domain/repositories/origin_repository.dart';

class SaveOrigin extends UseCase<void, SaveOriginParams> {
  final OriginRepository repository;

  SaveOrigin({required this.repository});

  @override
  Future<Either<Failure, void>> call(SaveOriginParams params) async {
    return await repository.saveOrigin(origin: params.origin);
  }
}

class SaveOriginParams {
  final Origin origin;

  SaveOriginParams({required this.origin});
}
