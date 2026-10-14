// Project imports:
import 'package:app_jspecas/core/config/environment_config.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/messenger/data/models/messenge_send_model.dart';
import 'package:app_jspecas/core/messenger/domain/entities/messenge_send.dart';

abstract class MessengerRemoteDatasource {
  Future<void> sendMessenge(MessengeSending messengeSending);
}

class MessengerRemoteDatasourceImpl implements MessengerRemoteDatasource {
  final RestClient restClient;
  final EnvironmentConfig environmentConfig;

  MessengerRemoteDatasourceImpl({
    required this.restClient,
    required this.environmentConfig,
  });

  @override
  Future<void> sendMessenge(MessengeSending messengeSending) async {
    await restClient.post(
      '/message',
      body: MessengeSendingModel.fromEntity(messengeSending).toJson(),
      headers: {
        'X-API-KEY': environmentConfig.apiKey,
      },
    );
  }
}
