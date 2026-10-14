// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/princing_table/domain/entities/pricing_table.dart';
import 'package:app_jspecas/modules/princing_table/domain/repositories/pricing_table_repository.dart';

class GetPricingTable extends UseCase<void, GetPricingTableParams> {
  final PricingTableRepository repository;

  GetPricingTable({required this.repository});

  @override
  Future<Either<Failure, PricingTable>> call(
      GetPricingTableParams params) async {
    return await repository.getPricingTable(id: params.id);
  }
}

class GetPricingTableParams {
  final int id;

  GetPricingTableParams({required this.id});
}
