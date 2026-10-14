import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/home/modules/content/domain/repositories/home_content_repository.dart';
import 'package:contentful_api/core/enum/types_entry_contentful.dart';
import 'package:contentful_api/core/model/mapping/mapping_entrys.dart';
import 'package:dartz/dartz.dart';

class GetHomeContentComponents extends UseCase<Components, GetTypeHomeParams> {
  final HomeContentRepository repository;

  GetHomeContentComponents({required this.repository});

  @override
  Future<Either<Failure, Components>> call(GetTypeHomeParams params) {
    return repository.getHomeContentComponents(
      coreTypeEntry: params.coreTypeEntry,
    );
  }
}

class GetTypeHomeParams {
  final CoreTypeEntry coreTypeEntry;

  GetTypeHomeParams({
    required this.coreTypeEntry,
  });
}
