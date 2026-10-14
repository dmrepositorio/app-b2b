// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/group/domain/entities/group.dart';

abstract class GroupRepository {
  Future<Either<Failure, List<Group>>> getGroups();
}
