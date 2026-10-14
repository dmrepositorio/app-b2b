// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/region/domain/entities/region.dart';

abstract class RegionRepository {
  Future<Either<Failure, List<Region>>> getRegions();
  Future<Either<Failure, void>> saveRegion(Region region);
  Either<Failure, Region> getCachedRegion();
}
