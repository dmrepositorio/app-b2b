// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/region/domain/entities/region.dart';
import 'package:app_jspecas/modules/region/domain/repositories/region_repository.dart';

class GetCachedRegion extends UseCaseSync<Region, NoParams> {
  final RegionRepository repository;

  GetCachedRegion({required this.repository});

  @override
  Either<Failure, Region> call(NoParams params) {
    return repository.getCachedRegion();
  }
}
