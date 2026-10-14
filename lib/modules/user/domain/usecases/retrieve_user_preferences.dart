import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/user/domain/entities/user_preferences.dart';
import 'package:app_jspecas/modules/user/domain/repositories/user_repository.dart';
import 'package:dartz/dartz.dart';

class RetrieveUserPreferences extends UseCaseSync<UserPreferences, NoParams> {
  final UserRepository repository;

  RetrieveUserPreferences({
    required this.repository,
  });

  @override
  Either<Failure, UserPreferences> call(NoParams params) {
    return repository.retrieveUserPreferences();
  }
}
