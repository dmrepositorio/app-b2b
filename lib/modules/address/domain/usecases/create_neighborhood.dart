// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/address/domain/entities/neighborhood.dart';
import 'package:app_jspecas/modules/address/domain/repositories/address_repository.dart';

class CreateNeighborhood
    extends UseCase<Neighborhood, CreateNeighborhoodParams> {
  CreateNeighborhood({
    required this.repository,
  });

  final AddressRepository repository;

  @override
  Future<Either<Failure, Neighborhood>> call(
      CreateNeighborhoodParams params) async {
    return repository.createNeighborhood(
      name: params.name,
    );
  }
}

class CreateNeighborhoodParams {
  final String name;

  CreateNeighborhoodParams({
    required this.name,
  });
}
