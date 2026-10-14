import 'package:contentful_api/core/enum/types_entry_contentful.dart';
import 'package:contentful_api/core/model/mapping/mapping_entrys.dart';
import 'package:contentful_api/modules/content/data/repositories/content_repository_impl.dart';

class FetchHomeContentComponents {
  FetchHomeContentComponents({required this.repository});
  final ContentRepositoryImpl repository;

  Future<Components> fetchHomeContentComponents({required CoreTypeEntry coreTypeEntry}) {
    return repository.fetchHomeContentComponents(coreTypeEntry: coreTypeEntry);
  }
}
