import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/user/domain/entities/user_preferences.dart';
import 'package:dartz/dartz.dart';

abstract interface class UserRepository {
  Either<Failure, UserPreferences> retrieveUserPreferences();
  Future<Either<Failure, void>> updateUserPreferences({
    required UserPreferences userPreferences,
  });
  Future<Either<Failure, void>> deleteUserPreferences();
}
