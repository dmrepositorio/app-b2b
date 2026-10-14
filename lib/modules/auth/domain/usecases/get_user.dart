// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/auth/domain/entities/user.dart';
import 'package:app_jspecas/modules/auth/domain/repositories/auth_repository.dart';

class GetUser extends UseCaseSync<User?, NoParams> {
  final AuthRepository repository;

  GetUser({required this.repository});

  @override
  Either<Failure, User?> call(NoParams params) {
    return repository.getUser();
  }
}
