// Dart imports:
import 'dart:convert';

// Project imports:
import 'package:app_jspecas/core/config/data/models/base_config_model.dart';
import 'package:app_jspecas/core/data/datasources/local_client.dart';

abstract interface class BaseConfigLocalDataSource {
  BaseConfigModel? getBaseConfig();
  Future<void> setFirstAccess({
    required bool isFirstAccess,
  });
}

class BaseConfigLocalDataSourceImpl implements BaseConfigLocalDataSource {
  final LocalClient localClient;

  BaseConfigLocalDataSourceImpl({required this.localClient});

  final String _baseConfigKey = 'CACHED_BASE_CONFIG';

  @override
  BaseConfigModel getBaseConfig() {
    final json = localClient.getValue<String>(key: _baseConfigKey);

    if (json != null) {
      return BaseConfigModel.fromJson(
        json: jsonDecode(
          json,
        ),
      );
    } else {
      _setBaseConfig(
        const BaseConfigModel(
          isFirstAccess: true,
        ),
      );
      return const BaseConfigModel(
        isFirstAccess: true,
      );
    }
  }

  @override
  Future<void> setFirstAccess({required bool isFirstAccess}) async {
    final baseConfig = getBaseConfig();

    await localClient.setValue(
      key: _baseConfigKey,
      value: jsonEncode(
        baseConfig
            .copyWith(
              isFirstAccess: isFirstAccess,
            )
            .toJson(),
      ),
    );
  }

  _setBaseConfig(BaseConfigModel baseConfig) {
    localClient.setValue(
      key: _baseConfigKey,
      value: jsonEncode(
        baseConfig.toJson(),
      ),
    );
  }
}
