// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/category/domain/entities/category.dart';
import 'package:app_jspecas/modules/category/domain/repositories/category_repository.dart';

class GetCategory extends UseCase<Category?, GetCategoryParams> {
  final CategoryRepository repository;
  GetCategory({required this.repository});

  @override
  Future<Either<Failure, Category?>> call(GetCategoryParams params) {
    return repository.getCategory(categoryId: params.categoryId);
  }
}

class GetCategoryParams {
  final String categoryId;
  GetCategoryParams({required this.categoryId});
}
