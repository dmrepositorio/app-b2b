// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/group/domain/entities/group.dart';
import 'package:app_jspecas/modules/group/domain/repositories/group_repository.dart';

class GetGroups extends UseCase<List<Group>, NoParams> {
  final GroupRepository repository;

  GetGroups({required this.repository});

  @override
  Future<Either<Failure, List<Group>>> call(NoParams params) async {
    return await repository.getGroups();
  }
}
