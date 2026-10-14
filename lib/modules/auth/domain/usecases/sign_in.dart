// Package imports:
import 'package:app_jspecas/modules/auth/domain/entities/auth_result.dart';
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/auth/domain/repositories/auth_repository.dart';

class SignIn extends UseCase<AuthResult, SignInParams> {
  final AuthRepository repository;

  SignIn({required this.repository});

  @override
  Future<Either<Failure, AuthResult>> call(SignInParams params) async {
    return repository.signIn(
      username: params.username,
      cgccpf: params.cgccpf,
      password: params.password,
      type: params.type,
    );
  }
}

class SignInParams {
  SignInParams({
    required this.username,
    required this.cgccpf,
    required this.password,
    required this.type,
  });

  final String username;
  final String cgccpf;
  final String password;
  final String type;
}
