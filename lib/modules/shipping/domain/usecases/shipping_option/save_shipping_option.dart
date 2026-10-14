// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_option.dart';
import 'package:app_jspecas/modules/shipping/domain/repositories/shipping_option_repository.dart';

class SaveShippingOption extends UseCase<void, SaveShippingOptionParams> {
  final ShippingOptionRepository repository;

  SaveShippingOption({
    required this.repository,
  });

  @override
  Future<Either<Failure, void>> call(SaveShippingOptionParams params) async {
    return await repository.saveShippingOption(
      shippingOption: params.shippingOption,
    );
  }
}

class SaveShippingOptionParams {
  final ShippingOption shippingOption;

  SaveShippingOptionParams({
    required this.shippingOption,
  });
}
