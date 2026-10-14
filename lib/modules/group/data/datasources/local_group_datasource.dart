// Dart imports:
import 'dart:convert';

// Project imports:
import 'package:app_jspecas/core/data/datasources/local_client.dart';
import 'package:app_jspecas/modules/group/data/models/group_model.dart';

abstract class LocalGroupDataSource {
  List<GroupModel> getGroups();
  Future<bool> cacheGroups(List<GroupModel> groupsToCache);
}

class LocalGroupDataSourceImpl implements LocalGroupDataSource {
  final LocalClient localClient;

  LocalGroupDataSourceImpl({required this.localClient});

  final String groupsKey = 'CACHED_GROUPS';

  @override
  List<GroupModel> getGroups() {
    final json = localClient.getValue<String>(key: groupsKey);

    if (json != null) {
      final List<dynamic> groupsJson = jsonDecode(json);

      return groupsJson
          .map(
            (groupJson) => GroupModel.fromJson(json: groupJson),
          )
          .toList();
    } else {
      throw Exception('Error getting groups from cache');
    }
  }

  @override
  Future<bool> cacheGroups(List<GroupModel> groupsToCache) {
    final json = jsonEncode(
      groupsToCache.map((group) => group.toJson()).toList(),
    );

    return localClient.setValue<String>(
      key: groupsKey,
      value: json,
    );
  }
}
