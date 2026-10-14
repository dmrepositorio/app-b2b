// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/princing_table/domain/repositories/pricing_table_repository.dart';

class DeletePricingTable extends UseCase<void, NoParams> {
  final PricingTableRepository repository;

  DeletePricingTable({required this.repository});

  @override
  Future<Either<Failure, void>> call(NoParams params) {
    return repository.deletePricingTable();
  }
}
