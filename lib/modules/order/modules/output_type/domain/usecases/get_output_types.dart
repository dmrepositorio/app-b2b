// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/modules/output_type/domain/entities/output_type.dart';
import 'package:app_jspecas/modules/order/modules/output_type/domain/repositories/output_type_repository.dart';

class GetOutputTypes extends UseCase<List<OutputType>, NoParams> {
  final OutputTypeRepository repository;

  GetOutputTypes({required this.repository});

  @override
  Future<Either<Failure, List<OutputType>>> call(NoParams params) async {
    return await repository.getOutputTypes();
  }
}
