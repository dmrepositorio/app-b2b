// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_type.dart';
import 'package:app_jspecas/modules/shipping/domain/repositories/shipping_type_repository.dart';

class GetShippingTypes extends UseCase<List<ShippingType>, NoParams> {
  final ShippingTypeRepository repository;

  GetShippingTypes({
    required this.repository,
  });

  @override
  Future<Either<Failure, List<ShippingType>>> call(NoParams params) async {
    return await repository.getShippingTypes();
  }
}
