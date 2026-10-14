// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/region/domain/entities/region.dart';
import 'package:app_jspecas/modules/region/domain/repositories/region_repository.dart';

class GetRegions extends UseCase<List<Region>, NoParams> {
  final RegionRepository repository;

  GetRegions({required this.repository});

  @override
  Future<Either<Failure, List<Region>>> call(NoParams params) async {
    return await repository.getRegions();
  }
}
