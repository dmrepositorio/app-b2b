import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/auth/domain/repositories/auth_repository.dart';
import 'package:dartz/dartz.dart';

class VerifyEmail extends UseCase<String, VerifyEmailParams> {
  final AuthRepository repository;

  VerifyEmail({
    required this.repository,
  });

  @override
  Future<Either<Failure, String>> call(VerifyEmailParams params) async {
    return repository.verifyEmail(
      cgccpf: params.cgccpf,
      verificationCode: params.verificationCode,
    );
  }
}

class VerifyEmailParams {
  VerifyEmailParams({
    required this.cgccpf,
    required this.verificationCode,
  });

  final String cgccpf;
  final String verificationCode;
}
