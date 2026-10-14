import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/user/data/datasources/user_local_datasource.dart';
import 'package:app_jspecas/modules/user/data/models/user_preferences_model.dart';
import 'package:app_jspecas/modules/user/domain/entities/user_preferences.dart';
import 'package:app_jspecas/modules/user/domain/repositories/user_repository.dart';
import 'package:dartz/dartz.dart';

class UserRepositoryImpl implements UserRepository {
  final UserLocalDataSource userLocalDataSource;

  UserRepositoryImpl({
    required this.userLocalDataSource,
  });
  @override
  Either<Failure, UserPreferences> retrieveUserPreferences() {
    try {
      final userPreferences = userLocalDataSource.retrieveUserPreferences();

      if (userPreferences == null) {
        return Right(UserPreferences.newUserPreferences());
      }

      return Right(userPreferences);
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> updateUserPreferences(
      {required UserPreferences userPreferences}) async {
    try {
      final result = await userLocalDataSource.updateUserPreferences(
        userPreferences: UserPreferencesModel.fromEntity(
          userPreferences: userPreferences,
        ),
      );
      if (result) {
        return const Right(null);
      }
      return Left(
        UnexpectedFailure(
          message: 'Erro ao atualizar as preferências do usuário',
        ),
      );
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> deleteUserPreferences() async {
    try {
      final result = await userLocalDataSource.deleteUserPreferences();
      if (result) {
        return const Right(null);
      }
      return Left(
        UnexpectedFailure(
          message: 'Erro ao deletar as preferências do usuário',
        ),
      );
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }
}
