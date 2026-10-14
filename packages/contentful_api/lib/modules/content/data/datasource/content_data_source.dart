import 'package:contentful_api/connect_api.dart';
import 'package:contentful_api/core/enum/types_entry_contentful.dart';
import 'package:contentful_api/core/model/mapping/mapping_entrys.dart';

abstract class ContentDataSource {
  Future<Components> fetchHomeContentComponents({required CoreTypeEntry coreTypeEntry});
}

class ContentDataSourceImpl implements ContentDataSource {
  ContentDataSourceImpl({required this.connectApi});
  final ConnectApi connectApi;

  @override
  Future<Components> fetchHomeContentComponents({required CoreTypeEntry coreTypeEntry}) async {
    return Components();
  }
}
