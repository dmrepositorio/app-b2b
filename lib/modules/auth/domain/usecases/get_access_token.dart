// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/auth/domain/repositories/auth_repository.dart';

class GetAccessToken extends UseCaseSync<String, NoParams> {
  final AuthRepository repository;

  GetAccessToken({required this.repository});

  @override
  Either<Failure, String> call(NoParams params) {
    return repository.getAccessToken();
  }
}
