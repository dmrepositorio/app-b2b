import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/auth/domain/repositories/auth_repository.dart';
import 'package:dartz/dartz.dart';

class ResetPassword extends UseCase<String, ResetPasswordParams> {
  final AuthRepository repository;

  ResetPassword({
    required this.repository,
  });

  @override
  Future<Either<Failure, String>> call(ResetPasswordParams params) async {
    return await repository.resetPassword(
      userId: params.userId,
      password: params.password,
      verificationCode: params.verificationCode,
    );
  }
}

class ResetPasswordParams {
  final String userId;
  final String password;
  final String verificationCode;

  ResetPasswordParams({
    required this.userId,
    required this.password,
    required this.verificationCode,
  });
}
