// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/category/domain/entities/category.dart';

abstract class CategoryRepository {
  Future<Either<Failure, Category>> getCategory({required String categoryId});
}
