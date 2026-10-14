// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_option.dart';
import 'package:app_jspecas/modules/shipping/domain/repositories/shipping_option_repository.dart';

class GetShippingOptions extends UseCase<List<ShippingOption>, NoParams> {
  final ShippingOptionRepository repository;

  GetShippingOptions({
    required this.repository,
  });

  @override
  Future<Either<Failure, List<ShippingOption>>> call(NoParams params) async {
    return await repository.getShippingOptions();
  }
}
