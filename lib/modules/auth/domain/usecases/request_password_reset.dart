import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/auth/domain/entities/password_reset_result.dart';
import 'package:app_jspecas/modules/auth/domain/repositories/auth_repository.dart';
import 'package:dartz/dartz.dart';

class RequestPasswordReset
    extends UseCase<PasswordResetResult, RequestPasswordResetParams> {
  final AuthRepository repository;

  RequestPasswordReset({
    required this.repository,
  });

  @override
  Future<Either<Failure, PasswordResetResult>> call(
      RequestPasswordResetParams params) async {
    return await repository.requestPasswordReset(cgccpf: params.cgccpf);
  }
}

class RequestPasswordResetParams {
  final String cgccpf;

  RequestPasswordResetParams({
    required this.cgccpf,
  });
}
