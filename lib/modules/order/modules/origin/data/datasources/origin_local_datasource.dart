// Dart imports:
import 'dart:convert';

// Project imports:
import 'package:app_jspecas/core/data/datasources/local_client.dart';
import 'package:app_jspecas/modules/order/modules/origin/data/models/origin_model.dart';

abstract class OriginLocalDataSource {
  OriginModel? getOrigin();
  Future<bool> saveOrigin({required OriginModel origin});
}

class OriginLocalDataSourceImpl implements OriginLocalDataSource {
  final LocalClient localClient;

  OriginLocalDataSourceImpl({
    required this.localClient,
  });

  final String _originKey = 'CACHED_ORIGIN';

  @override
  OriginModel? getOrigin() {
    final json = localClient.getValue<String>(key: _originKey);

    return json != null
        ? OriginModel.fromJson(
            json: jsonDecode(json),
          )
        : null;
  }

  @override
  Future<bool> saveOrigin({required OriginModel origin}) {
    return localClient.setValue<String>(
      key: _originKey,
      value: jsonEncode(origin.toJson()),
    );
  }
}
