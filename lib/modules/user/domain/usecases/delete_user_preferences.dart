import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/user/domain/repositories/user_repository.dart';
import 'package:dartz/dartz.dart';

class DeleteUserPreferences extends UseCase<void, NoParams> {
  final UserRepository repository;

  DeleteUserPreferences({required this.repository});

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return repository.deleteUserPreferences();
  }
}
