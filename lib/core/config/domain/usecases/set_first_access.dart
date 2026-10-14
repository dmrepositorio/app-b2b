// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/config/domain/repositories/base_config_repository.dart';
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';

class SetFirstAccess extends UseCase<void, SetFirstAccessParams> {
  final BaseConfigRepository repository;

  SetFirstAccess({required this.repository});

  @override
  Future<Either<Failure, void>> call(SetFirstAccessParams params) async {
    return await repository.setFirstAccess(isFirstAccess: params.isFirstAccess);
  }
}

class SetFirstAccessParams {
  final bool isFirstAccess;

  SetFirstAccessParams({required this.isFirstAccess});
}
