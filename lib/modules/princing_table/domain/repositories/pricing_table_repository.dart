// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/princing_table/domain/entities/pricing_table.dart';

abstract class PricingTableRepository {
  Future<Either<Failure, PricingTable>> getPricingTable({required int id});
  Future<Either<Failure, void>> savePricingTable(
      {required PricingTable pricingTable});
  Either<Failure, PricingTable> getCachedPricingTable();
  Future<Either<Failure, void>> deletePricingTable();
}
