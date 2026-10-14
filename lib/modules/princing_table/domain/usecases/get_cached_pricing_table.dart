// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/princing_table/domain/entities/pricing_table.dart';
import 'package:app_jspecas/modules/princing_table/domain/repositories/pricing_table_repository.dart';

class GetCachedPricingTable implements UseCaseSync<PricingTable, NoParams> {
  final PricingTableRepository repository;

  GetCachedPricingTable({required this.repository});

  @override
  Either<Failure, PricingTable> call(NoParams params) {
    return repository.getCachedPricingTable();
  }
}
