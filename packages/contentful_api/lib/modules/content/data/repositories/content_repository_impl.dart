import 'package:contentful_api/core/enum/types_entry_contentful.dart';
import 'package:contentful_api/core/model/mapping/mapping_entrys.dart';
import 'package:contentful_api/modules/content/data/datasource/content_data_source.dart';

class ContentRepositoryImpl {
  ContentRepositoryImpl({required this.source});
  final ContentDataSource source;

  Future<Components> fetchHomeContentComponents({required CoreTypeEntry coreTypeEntry}) {
    return source.fetchHomeContentComponents(coreTypeEntry: coreTypeEntry);
  }
}
