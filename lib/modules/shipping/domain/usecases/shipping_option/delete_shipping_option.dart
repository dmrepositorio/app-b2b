// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/shipping/domain/repositories/shipping_option_repository.dart';

class DeleteShippingOption extends UseCase<void, NoParams> {
  final ShippingOptionRepository repository;

  DeleteShippingOption({required this.repository});

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.deleteShippingOption();
  }
}
