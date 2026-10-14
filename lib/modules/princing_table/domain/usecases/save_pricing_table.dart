// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/princing_table/domain/entities/pricing_table.dart';
import 'package:app_jspecas/modules/princing_table/domain/repositories/pricing_table_repository.dart';

class SavePricingTable extends UseCase<void, SavePricingTableParams> {
  final PricingTableRepository repository;

  SavePricingTable({required this.repository});

  @override
  Future<Either<Failure, void>> call(SavePricingTableParams params) async {
    return await repository.savePricingTable(pricingTable: params.pricingTable);
  }
}

class SavePricingTableParams {
  final PricingTable pricingTable;

  const SavePricingTableParams({required this.pricingTable});
}
