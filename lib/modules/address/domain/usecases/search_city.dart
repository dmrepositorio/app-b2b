// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/address/domain/entities/city.dart';
import 'package:app_jspecas/modules/address/domain/repositories/address_repository.dart';

class SearchCity extends UseCase<List<City>, SearchCityParams> {
  final AddressRepository repository;

  SearchCity({required this.repository});

  @override
  Future<Either<Failure, List<City>>> call(SearchCityParams params) {
    return repository.searchCity(query: params.query);
  }
}

class SearchCityParams {
  final String query;

  SearchCityParams({required this.query});
}
