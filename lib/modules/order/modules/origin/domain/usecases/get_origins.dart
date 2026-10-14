// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/modules/origin/domain/entities/origin.dart';
import 'package:app_jspecas/modules/order/modules/origin/domain/repositories/origin_repository.dart';

class GetOrigins extends UseCase<List<Origin>, NoParams> {
  final OriginRepository repository;

  GetOrigins({required this.repository});

  @override
  Future<Either<Failure, List<Origin>>> call(NoParams params) async {
    return await repository.getOrigins();
  }
}
