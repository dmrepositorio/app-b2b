// Package imports:
import 'package:app_jspecas/modules/auth/domain/entities/user_exists_status.dart';
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/auth/domain/repositories/auth_repository.dart';

class UserExists extends UseCase<UserExistsStatus, UserExistParams> {
  final AuthRepository repository;

  UserExists({required this.repository});

  @override
  Future<Either<Failure, UserExistsStatus>> call(UserExistParams params) async {
    return repository.userExists(cgccpf: params.cgccpf);
  }
}

class UserExistParams {
  UserExistParams({required this.cgccpf});

  final String cgccpf;
}
