import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/auth/domain/repositories/auth_repository.dart';
import 'package:contentful_api/core/model/mapping/mapping_entrys.dart';
import 'package:dartz/dartz.dart';

class FetchSignInComponents extends UseCase<Components, NoParams> {
  final AuthRepository repository;

  FetchSignInComponents({required this.repository});

  @override
  Future<Either<Failure, Components>> call(NoParams params) {
    return repository.fetchSignInComponents();
  }
}
