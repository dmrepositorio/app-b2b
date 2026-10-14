// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/address/domain/entities/street_address.dart';
import 'package:app_jspecas/modules/address/domain/repositories/address_repository.dart';

class SearchStreetAddress
    extends UseCase<List<StreetAddress>, SearchStreetAddressParams> {
  final AddressRepository repository;

  SearchStreetAddress({required this.repository});

  @override
  Future<Either<Failure, List<StreetAddress>>> call(
      SearchStreetAddressParams params) {
    return repository.searchStreetAddress(query: params.query);
  }
}

class SearchStreetAddressParams {
  final String query;

  SearchStreetAddressParams({required this.query});
}
