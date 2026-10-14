// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_option.dart';

abstract class ShippingOptionRepository {
  Future<Either<Failure, List<ShippingOption>>> getShippingOptions();
  Either<Failure, ShippingOption?> retrieveShippingOption();
  Future<Either<Failure, void>> saveShippingOption({
    required ShippingOption shippingOption,
  });
  Future<Either<Failure, void>> deleteShippingOption();
}
