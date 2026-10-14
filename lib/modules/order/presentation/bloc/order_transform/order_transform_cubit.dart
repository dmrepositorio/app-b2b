import 'dart:ui';

import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/company/domain/usecases/retrieve_company.dart';
import 'package:app_jspecas/modules/order/data/models/order_item_model.dart';
import 'package:app_jspecas/modules/order/data/models/order_model.dart';
import 'package:app_jspecas/modules/order/domain/entities/order.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_item.dart';
import 'package:app_jspecas/modules/order/domain/usecases/get_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/transform_order.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_transform/order_transform_state.dart';
import 'package:app_jspecas/modules/princing_table/domain/entities/pricing_table.dart';
import 'package:app_jspecas/modules/princing_table/domain/usecases/get_cached_pricing_table.dart';
import 'package:bloc/bloc.dart';

class OrderTransformCubit extends Cubit<OrderTransformState> {
  late final TransformOrder _transformOrder;
  late final GetOrder _getOrder;
  late final RetrieveCompany _retrieveCompany;
  late final GetCachedPricingTable _getCachedPricingTable;

  Order? _order;

  final List<OrderItem> _itemsToTransform = [];

  OrderTransformCubit({
    required TransformOrder transformOrder,
    required GetOrder getOrder,
    required RetrieveCompany retrieveCompany,
    required GetCachedPricingTable getCachedPricingTable,
  }) : super(OrderTransformInitial()) {
    _transformOrder = transformOrder;
    _getOrder = getOrder;
    _retrieveCompany = retrieveCompany;
    _getCachedPricingTable = getCachedPricingTable;
  }

  Order? get order => _order;
  List<OrderItem> get orderItems {
    //if the item has one quantity and no pending quantity, it should not be displayed
    return _order!.items
        .where((element) => element.quantity > 1 || element.pendingQuantity > 0)
        .toList();
  }

  Company? get company => _retrieveCompany(NoParams()).getOrElse(() => null);
  PricingTable? get pricingTable =>
      _getCachedPricingTable(NoParams()).fold((l) => null, (r) => r);

  List<OrderItem> get itemsToTransform => _itemsToTransform;
  num get pendingTotal {
    return itemsTotal - totalToTransform;
  }

  num get totalToTransform => _itemsToTransform.fold<num>(
      0,
      (previousValue, element) =>
          previousValue + element.price * element.quantity);

  num get itemsTotal => _order!.items.fold<num>(
      0,
      (previousValue, element) =>
          previousValue + element.price * element.pendingQuantity);

  Future<void> loadOrder({
    int? orderId,
    bool showMainLoader = true,
  }) async {
    emit(OrderTransformLoading());

    if (orderId == null) {
      emit(
        OrderTransformLoaded(),
      );
      return;
    }

    if (company == null) {
      emit(
        OrderTransformError(
          message: 'Nenhuma empresa encontrada.',
        ),
      );
      return;
    }

    if (pricingTable == null) {
      emit(
        OrderTransformError(
          message: 'Nenhuma tabela de preços encontrada.',
        ),
      );
      return;
    }

    final orderResult = await _getOrder(
      GetOrderParams(
        id: orderId,
        companyId: company!.id.toInt(),
        pricingTableId: pricingTable!.id.toInt(),
      ),
    );

    orderResult.fold(
      (failure) => emit(
        OrderTransformError(
          message: Helpers.mapFailureToMessage(failure),
        ),
      ),
      (order) async {
        _order = order;

        emit(
          OrderTransformLoaded(
            orderId: order.orderHeader.id,
          ),
        );
      },
    );
  }

  Future<void> transformOrder({
    required Order order,
    bool allowPartial = false,
    bool confirm = false,
    VoidCallback? onTransformed,
  }) async {
    emit(OrderTransformLoading(force: true));

    if (allowPartial && _itemsToTransform.isEmpty) {
      emit(OrderTransformError(
        message: 'Selecione ao menos um item!',
      ));
      return;
    }
    late Order orderToTransform;
    if (allowPartial) {
      orderToTransform = OrderModel.fromEntity(order: order).copyWith(
        items: _itemsToTransform
            .map(
              (item) => OrderItemModel.fromEntity(entity: item),
            )
            .toList(),
      );
    } else {
      orderToTransform = order;
    }

    final transformOrderResult = await _transformOrder(
      TransformOrderParams(
        allowPartial: allowPartial,
        confirm: confirm,
        order: orderToTransform,
      ),
    );

    transformOrderResult.fold((failure) {
      emit(OrderTransformError(
        message: Helpers.mapFailureToMessage(failure),
      ));
    }, (transformOrderResult) {
      emit(OrderTransformLoaded(
        orderId: order.orderHeader.id,
        transformedId: transformOrderResult,
      ));
      onTransformed?.call();
    });
  }

  void updateItemsToTransform(OrderItem item, {bool isQuantityChange = false}) {
    emit(OrderTransformLoading());

    final existingItemIndex =
        _itemsToTransform.indexWhere((i) => i.sequence == item.sequence);

    if (existingItemIndex != -1) {
      if (_itemsToTransform[existingItemIndex].quantity != item.quantity) {
        _itemsToTransform[existingItemIndex] = item;
        emit(OrderTransformItemUpdated());
      } else {
        if (!isQuantityChange) {
          _itemsToTransform.removeAt(existingItemIndex);
          emit(OrderTransformItemRemoved());
        }
      }
    } else {
      _itemsToTransform.add(item);
      emit(OrderTransformItemAdded());
    }
  }

  void updateOrderItems(OrderItem item, int quantity) {
    emit(OrderTransformLoading());
    final index = _order!.items
        .indexWhere((element) => element.sequence == item.sequence);
    if (index != -1) {
      _order!.items[index] = OrderItemModel.fromEntity(entity: item).copyWith(
        price: item.price * quantity,
        quantity: quantity,
      );
    }
    emit(OrderTransformLoaded());
  }

  void clear() {
    _itemsToTransform.clear();
    emit(OrderTransformInitial());
  }
}
