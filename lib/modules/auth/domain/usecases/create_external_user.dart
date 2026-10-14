import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/auth/domain/repositories/auth_repository.dart';
import 'package:dartz/dartz.dart';

class CreateExternalUser extends UseCase<String, CreateExternalUserParams> {
  final AuthRepository repository;
  CreateExternalUser({
    required this.repository,
  });

  @override
  Future<Either<Failure, String>> call(CreateExternalUserParams params) {
    return repository.createExternalUser(
      cgccpf: params.cgccpf,
      password: params.password,
    );
  }
}

class CreateExternalUserParams {
  CreateExternalUserParams({
    required this.cgccpf,
    required this.password,
  });

  final String cgccpf;
  final String password;
}
