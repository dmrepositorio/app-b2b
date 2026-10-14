// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/address/data/datasources/address_remote_datasource.dart';
import 'package:app_jspecas/modules/address/domain/entities/address.dart';
import 'package:app_jspecas/modules/address/domain/entities/city.dart';
import 'package:app_jspecas/modules/address/domain/entities/federal_unit.dart';
import 'package:app_jspecas/modules/address/domain/entities/neighborhood.dart';
import 'package:app_jspecas/modules/address/domain/entities/street_address.dart';
import 'package:app_jspecas/modules/address/domain/entities/street_address_type.dart';
import 'package:app_jspecas/modules/address/domain/repositories/address_repository.dart';

class AddressRepositoryImpl implements AddressRepository {
  final AddressRemoteDatasource addressRemoteDatasource;

  AddressRepositoryImpl({required this.addressRemoteDatasource});

  @override
  Future<Either<Failure, City>> createCity({
    required String name,
    required String federalUnitId,
  }) async {
    try {
      final result = await addressRemoteDatasource.createCity(
        name: name,
        federalUnitId: federalUnitId,
      );
      return Right(result);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Neighborhood>> createNeighborhood({
    required String name,
  }) async {
    try {
      final result = await addressRemoteDatasource.createNeighborhood(
        name: name,
      );
      return Right(result);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, StreetAddress>> createStreetAddress({
    required String type,
    required String description,
  }) async {
    try {
      final result = await addressRemoteDatasource.createStreetAddress(
        type: type,
        description: description,
      );
      return Right(result);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<Address>>> getAddressByPostalCode(
      {required String postalCode}) async {
    try {
      final result = await addressRemoteDatasource.getAddressByPostalCode(
        postalCode: postalCode,
      );
      return Right(result);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<FederalUnit>>> getFederalUnits() async {
    try {
      final result = await addressRemoteDatasource.getFederalUnits();
      return Right(result);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<StreetAddressType>>>
      getStreetAddressTypes() async {
    try {
      final result = await addressRemoteDatasource.getStreetAddressTypes();
      return Right(result);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<City>>> searchCity(
      {required String query}) async {
    try {
      final result = await addressRemoteDatasource.searchCity(
        query: query,
      );
      return Right(result);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<Neighborhood>>> searchNeighborhood(
      {required String query}) async {
    try {
      final result = await addressRemoteDatasource.searchNeighborhood(
        query: query,
      );
      return Right(result);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<StreetAddress>>> searchStreetAddress(
      {required String query}) async {
    try {
      final result = await addressRemoteDatasource.searchStreetAddress(
        query: query,
      );
      return Right(result);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }
}
