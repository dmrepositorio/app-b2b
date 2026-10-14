// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_option.dart';
import 'package:app_jspecas/modules/shipping/domain/repositories/shipping_option_repository.dart';

class RetrieveShippingOption extends UseCaseSync<ShippingOption?, NoParams> {
  final ShippingOptionRepository repository;

  RetrieveShippingOption({
    required this.repository,
  });

  @override
  Either<Failure, ShippingOption?> call(NoParams params) {
    return repository.retrieveShippingOption();
  }
}
