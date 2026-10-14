// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/region/domain/entities/region.dart';
import 'package:app_jspecas/modules/region/domain/repositories/region_repository.dart';

class SaveRegion extends UseCase<void, SaveRegionParams> {
  final RegionRepository repository;

  SaveRegion({required this.repository});

  @override
  Future<Either<Failure, void>> call(SaveRegionParams params) async {
    return await repository.saveRegion(params.region);
  }
}

class SaveRegionParams {
  final Region region;

  SaveRegionParams({required this.region});
}
