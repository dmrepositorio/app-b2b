// Dart imports:
import 'dart:async';
import 'dart:convert';

// Project imports:
import 'package:app_jspecas/core/data/datasources/local_client.dart';
import 'package:app_jspecas/modules/order/data/models/active_order_model.dart';
import 'package:app_jspecas/modules/order/data/models/order_filters_model.dart';
import 'package:app_jspecas/modules/order/data/models/order_item_model.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';

abstract interface class OrderLocalDataSource {
  OrderWalletStage? retrieveOrderStage();
  Future<bool> updateOrderStage({required OrderWalletStage stage});
  Future<bool> saveActiveOrder({required ActiveOrderModel activeOrder});
  Future<bool> deleteActiveOrder();
  ActiveOrderModel? retrieveActiveOrder();
  Future<bool> upsertActiveOrderItems({
    required List<OrderItemModel> orderItems,
  });
  List<OrderItemModel> retrieveActiveOrderItems();

  Future<bool> saveFilters({
    required OrderFiltersModel filters,
  });
  OrderFiltersModel retrieveFilters();

  Future<bool> clearFilters();
}

class OrderLocalDataSourceImpl implements OrderLocalDataSource {
  final LocalClient localClient;

  OrderLocalDataSourceImpl({required this.localClient});

  final String _orderStageKey = 'CACHE_ORDER_STAGE_KEY';
  final String _activeOrderKey = 'CACHE_ACTIVE_ORDER_KEY';
  final String _activeOrderItemsKey = 'CACHE_ACTIVE_ORDER_ITEMS_KEY';
  final String _filtersKey = 'CACHE_FILTER_KEY';

  @override
  Future<bool> updateOrderStage({required OrderWalletStage stage}) {
    return localClient.setValue<String>(
      key: _orderStageKey,
      value: stage.toString(),
    );
  }

  @override
  OrderWalletStage? retrieveOrderStage() {
    final json = localClient.getValue<String>(key: _orderStageKey);

    return json != null
        ? OrderWalletStage.values
            .firstWhere((element) => element.toString() == json)
        : null;
  }

  @override
  Future<bool> saveActiveOrder({required ActiveOrderModel activeOrder}) {
    return localClient.setValue<String>(
      key: _activeOrderKey,
      value: jsonEncode(activeOrder.toJson()),
    );
  }

  @override
  Future<bool> saveFilters({
    required OrderFiltersModel filters,
  }) {
    return localClient.setValue<String>(
      key: _filtersKey,
      value: jsonEncode(
        filters.toJson(),
      ),
    );
  }

  @override
  OrderFiltersModel retrieveFilters() {
    final json = localClient.getValue<String>(key: _filtersKey);

    return json != null
        ? OrderFiltersModel.fromJson(jsonDecode(json))
        : const OrderFiltersModel();
  }

  @override
  Future<bool> clearFilters() async {
    return localClient.deleteValue(key: _filtersKey);
  }

  @override
  ActiveOrderModel? retrieveActiveOrder() {
    final json = localClient.getValue<String>(key: _activeOrderKey);

    return json != null
        ? ActiveOrderModel.fromJson(json: jsonDecode(json))
        : null;
  }

  @override
  Future<bool> deleteActiveOrder() {
    return localClient.deleteValue(key: _activeOrderKey);
  }

  @override
  Future<bool> upsertActiveOrderItems({
    required List<OrderItemModel> orderItems,
  }) {
    final List<Map<String, dynamic>> list = orderItems
        .map((e) => OrderItemModel.fromEntity(entity: e).toJson())
        .toList()
        .cast<Map<String, dynamic>>();

    return localClient.setValue<String>(
      key: _activeOrderItemsKey,
      value: jsonEncode(list),
    );
  }

  @override
  List<OrderItemModel> retrieveActiveOrderItems() {
    final json = localClient.getValue<String>(key: _activeOrderItemsKey);

    if (json != null) {
      final List<dynamic> list = jsonDecode(json);
      return list
          .map((e) => OrderItemModel.fromJson(json: e))
          .toList()
          .cast<OrderItemModel>();
    }

    return [];
  }
}
