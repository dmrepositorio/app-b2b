// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/auth/domain/repositories/auth_repository.dart';

class IsSignedIn extends UseCaseSync<bool, NoParams> {
  final AuthRepository repository;

  IsSignedIn({required this.repository});

  @override
  Either<Failure, bool> call(NoParams params) {
    return repository.isSignedIn();
  }
}
