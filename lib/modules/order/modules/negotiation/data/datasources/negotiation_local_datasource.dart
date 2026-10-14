// Dart imports:
import 'dart:convert';

// Project imports:
import 'package:app_jspecas/core/data/datasources/local_client.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/data/models/negotiation_model.dart';

abstract class NegotiationLocalDataSource {
  NegotiationModel? getNegotiation();
  Future<bool> saveNegotiation({required NegotiationModel negotiation});
}

class NegotiationLocalDataSourceImpl implements NegotiationLocalDataSource {
  final LocalClient localClient;

  NegotiationLocalDataSourceImpl({required this.localClient});

  final String _negotiationKey = 'CACHED_NEGOTIATION';

  @override
  NegotiationModel? getNegotiation() {
    final json = localClient.getValue<String>(key: _negotiationKey);

    return json != null
        ? NegotiationModel.fromJson(
            json: jsonDecode(json),
          )
        : null;
  }

  @override
  Future<bool> saveNegotiation({required NegotiationModel negotiation}) {
    return localClient.setValue<String>(
      key: _negotiationKey,
      value: jsonEncode(negotiation.toJson()),
    );
  }
}
