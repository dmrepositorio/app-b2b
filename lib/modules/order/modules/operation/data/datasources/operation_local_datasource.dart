// Dart imports:
import 'dart:convert';

// Project imports:
import 'package:app_jspecas/core/data/datasources/local_client.dart';
import 'package:app_jspecas/modules/order/modules/operation/data/models/operation_model.dart';

abstract class OperationLocalDataSource {
  OperationModel? getOperation();
  Future<bool> saveOperation({required OperationModel operation});
}

class OperationLocalDataSourceImpl extends OperationLocalDataSource {
  final LocalClient localClient;

  OperationLocalDataSourceImpl({required this.localClient});

  final String _operationKey = 'CACHED_OPERATION';

  @override
  OperationModel? getOperation() {
    final json = localClient.getValue<String>(key: _operationKey);

    return json != null
        ? OperationModel.fromJson(
            json: jsonDecode(json),
          )
        : null;
  }

  @override
  Future<bool> saveOperation({required OperationModel operation}) {
    return localClient.setValue<String>(
      key: _operationKey,
      value: jsonEncode(operation.toJson()),
    );
  }
}
