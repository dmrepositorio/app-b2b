// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/modules/output_type/domain/entities/output_type.dart';

abstract interface class OutputTypeRepository {
  Future<Either<Failure, List<OutputType>>> getOutputTypes();
}
