import 'package:contentful_api/core/enum/types_entry_contentful.dart';
import 'package:contentful_api/core/model/mapping/mapping_entrys.dart';
import 'package:dartz/dartz.dart' show Either;

import 'package:app_jspecas/core/errors/failures.dart';

abstract class HomeContentRepository {
  Future<Either<Failure, Components>> getHomeContentComponents({
    required CoreTypeEntry coreTypeEntry,
  });
}
