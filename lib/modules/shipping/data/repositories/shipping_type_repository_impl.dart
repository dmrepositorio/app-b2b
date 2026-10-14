// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/shipping/data/datasources/shipping_type/shipping_type_remove_datasource.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_type.dart';
import 'package:app_jspecas/modules/shipping/domain/repositories/shipping_type_repository.dart';

class ShippingTypeRepositoryImpl implements ShippingTypeRepository {
  final ShippingTypeRemoteDataSource remoteDataSource;

  ShippingTypeRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  Future<Either<Failure, List<ShippingType>>> getShippingTypes() async {
    try {
      final remoteShippingTypes = await remoteDataSource.getShippingTypes();

      return Right(remoteShippingTypes);
    } on ServerException catch (e) {
      return Future.value(
        Left(
          ServerFailure(
            title: e.title,
            statusCode: e.statusCode,
            message: e.message,
          ),
        ),
      );
    } on Exception catch (e) {
      return Future.value(
        Left(
          UnexpectedFailure(
            message: e.toString(),
          ),
        ),
      );
    }
  }
}
