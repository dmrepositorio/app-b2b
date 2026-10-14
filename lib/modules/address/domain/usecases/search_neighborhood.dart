// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/address/domain/entities/neighborhood.dart';
import 'package:app_jspecas/modules/address/domain/repositories/address_repository.dart';

class SearchNeighborhood
    extends UseCase<List<Neighborhood>, SearchNeighborhoodParams> {
  final AddressRepository repository;

  SearchNeighborhood({required this.repository});

  @override
  Future<Either<Failure, List<Neighborhood>>> call(
      SearchNeighborhoodParams params) {
    return repository.searchNeighborhood(query: params.query);
  }
}

class SearchNeighborhoodParams {
  final String query;

  SearchNeighborhoodParams({required this.query});
}
