import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/user/domain/entities/user_preferences.dart';
import 'package:app_jspecas/modules/user/domain/repositories/user_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

class UpdateUserPreferences extends UseCase<void, UpdateUserPreferencesParams> {
  final UserRepository repository;

  UpdateUserPreferences({required this.repository});

  @override
  Future<Either<Failure, void>> call(UpdateUserPreferencesParams params) async {
    return repository.updateUserPreferences(
      userPreferences: params.userPreferences,
    );
  }
}

class UpdateUserPreferencesParams extends Equatable {
  final UserPreferences userPreferences;

  const UpdateUserPreferencesParams({required this.userPreferences});

  @override
  List<Object?> get props => [userPreferences];
}
