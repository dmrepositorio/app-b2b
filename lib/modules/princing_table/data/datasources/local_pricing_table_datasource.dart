// Dart imports:
import 'dart:convert';

// Project imports:
import 'package:app_jspecas/core/data/datasources/local_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/modules/princing_table/data/models/pricing_table_model.dart';

abstract class LocalPricingTableDataSource {
  PricingTableModel getPricingTable();
  Future<bool> cachePricingTable({
    required PricingTableModel pricingTableToCache,
  });
  Future<bool> deletePricingTable();
}

class LocalPricingTableDataSourceImpl implements LocalPricingTableDataSource {
  final LocalClient localClient;

  LocalPricingTableDataSourceImpl({required this.localClient});

  final String pricingTableKey = 'CACHED_PRICING_TABLE';

  @override
  Future<bool> cachePricingTable(
      {required PricingTableModel pricingTableToCache}) async {
    final json = jsonEncode(pricingTableToCache.toJson());

    return await localClient.setValue<String>(
      key: pricingTableKey,
      value: json,
    );
  }

  @override
  PricingTableModel getPricingTable() {
    final json = localClient.getValue<String>(key: pricingTableKey);

    if (json != null) {
      return PricingTableModel.fromJson(
        json: jsonDecode(json),
      );
    }

    throw const CacheException(
      title: 'Erro ao buscar tabela de preços',
      message: 'Nenhuma tabela de preços encontrada',
    );
  }

  @override
  Future<bool> deletePricingTable() async {
    return await localClient.deleteValue(key: pricingTableKey);
  }
}
