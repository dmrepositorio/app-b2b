// Dart imports:
import 'dart:convert';

// Project imports:
import 'package:app_jspecas/core/data/datasources/local_client.dart';
import 'package:app_jspecas/modules/shipping/data/models/shipping_option_model.dart';

abstract class ShippingOptionLocalDataSource {
  Future<bool> cacheShippingOption(
      {required ShippingOptionModel shippingOptionToCache});
  ShippingOptionModel? getShippingOption();
  Future<bool> deleteShippingOption();
}

class ShippingOptionLocalDataSourceImpl
    implements ShippingOptionLocalDataSource {
  final LocalClient localClient;

  ShippingOptionLocalDataSourceImpl({
    required this.localClient,
  });

  final String _shippingOptionKey = 'CACHED_SHIPPING_OPTION';

  @override
  ShippingOptionModel? getShippingOption() {
    final json = localClient.getValue<String>(key: _shippingOptionKey);

    return json != null
        ? ShippingOptionModel.fromJson(
            json: jsonDecode(json),
          )
        : null;
  }

  @override
  Future<bool> cacheShippingOption(
      {required ShippingOptionModel shippingOptionToCache}) async {
    final json = jsonEncode(shippingOptionToCache.toJson());

    return await localClient.setValue<String>(
      key: _shippingOptionKey,
      value: json,
    );
  }

  @override
  Future<bool> deleteShippingOption() async {
    return await localClient.deleteValue(key: _shippingOptionKey);
  }
}
