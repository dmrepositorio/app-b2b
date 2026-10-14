import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/auth/domain/repositories/auth_repository.dart';
import 'package:dartz/dartz.dart';

class RegenerateVerificationCode
    extends UseCase<String, RegenerateVerificationCodeParams> {
  final AuthRepository repository;
  RegenerateVerificationCode({
    required this.repository,
  });

  @override
  Future<Either<Failure, String>> call(
      RegenerateVerificationCodeParams params) {
    return repository.regenerateVerificationCode(
      cgccpf: params.cgccpf,
    );
  }
}

class RegenerateVerificationCodeParams {
  RegenerateVerificationCodeParams({
    required this.cgccpf,
  });

  final String cgccpf;
}
