// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/group/data/models/group_model.dart';

abstract class RemoteGroupDataSource {
  Future<List<GroupModel>> getGroups();
}

class RemoteGroupDataSourceImpl implements RemoteGroupDataSource {
  final RestClient restClient;

  RemoteGroupDataSourceImpl({
    required this.restClient,
  });

  @override
  Future<List<GroupModel>> getGroups() async {
    final response = await restClient.get(
      '/groups',
    );

    final responseList = response as List;

    return responseList.map((e) => GroupModel.fromJson(json: e)).toList();
  }
}
