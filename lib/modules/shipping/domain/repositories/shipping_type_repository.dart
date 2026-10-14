// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_type.dart';

abstract interface class ShippingTypeRepository {
  Future<Either<Failure, List<ShippingType>>> getShippingTypes();
}
