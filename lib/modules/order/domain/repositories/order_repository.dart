// Package imports:
import 'package:app_jspecas/modules/order/data/models/order_filters_model.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_filters.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_listing_sort.dart';
import 'package:app_jspecas/modules/order/domain/entities/simulate_order_shipping.dart';
import 'package:dartz/dartz.dart' show Either;

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/clearance/domain/entities/clearance.dart';
import 'package:app_jspecas/modules/order/domain/entities/active_order.dart';
import 'package:app_jspecas/modules/order/domain/entities/order.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_header.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_info.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_item.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_item_result.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_listing.dart';
import 'package:app_jspecas/modules/order/domain/entities/data_pdf.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_result.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products.dart';

abstract interface class OrderRepository {
  Future<Either<Failure, int>> upsertOrderHeader({
    required OrderHeader orderHeader,
    String? status,
    String? digitalOrigin,
    String? platform,
    required OrderWalletStage stage,
  });
  Future<Either<Failure, List<OrderListing>>> getOrders({
    num? sellerId,
    num? customerId,
    required OrderFilters? filters,
    required SortField? sortField,
    required SortType? sortType,
    required String? search,
    int? page,
  });

  Future<Either<Failure, Order>> getOrder({
    required int id,
    required int pricingTableId,
    required int companyId,
  });

  Future<Either<Failure, OrderInfo>> getOrderInfo({
    required num operationTypeId,
  });

  Future<Either<Failure, Either<List<Clearance>, OrderItemResult>>>
      upsertOrderItem({
    required OrderItem orderItem,
    String? status,
  });

  Future<Either<Failure, OrderResult>> confirmOrder({
    required int orderId,
  });

  Future<Either<Failure, void>> deleteOrder({
    required int orderId,
    required int operationType,
  });

  Future<Either<Failure, OrderResult>> initiateExternalUserOrder({
    required num sellerId,
    required num companyId,
    required num negotiationCompanyId,
    required num operationTypeId,
    required num customerId,
    required num pricingTableId,
    required num resultCenterId,
  });

  Future<Either<Failure, void>> deleteOrderItem({
    required int orderId,
    required int sequence,
  });

  Future<Either<Failure, DataPdf>> getOrderPdf({
    required int orderId,
  });

  Future<Either<Failure, num>> transformOrder({
    required Order order,
    bool allowPartial = false,
    bool confirm = false,
  });
  Future<Either<Failure, void>> saveActiveOrder({
    required ActiveOrder activeOrder,
  });
  Future<Either<Failure, void>> saveFilters({
    required OrderFilters filters,
  });
  Either<Failure, OrderFiltersModel> retrieveFilters();
  Future<Either<Failure, void>> deleteActiveOrder();
  Either<Failure, ActiveOrder?> retrieveActiveOrder();
  Future<Either<Failure, void>> updateOrderStage({
    required OrderWalletStage stage,
  });
  Either<Failure, OrderWalletStage?> retrieveOrderStage();

  Future<Either<Failure, DataPdf>> getBoletoPdf({
    required String url,
    required int orderId,
  });

  Future<Either<Failure, DataPdf>> getNfePdf({
    required num nfeId,
  });

  Future<Either<Failure, List<SimulateOrderShipping>>> generateShippingOrder({
    required num orderId,
  });

  Future<Either<Failure, void>> selectShippingOrder({
    required num orderId,
    required num simulateId,
  });

  Either<Failure, List<OrderItem>> retrieveActiveOrderItems();

  Future<Either<Failure, void>> upsertActiveOrderItems({
    required List<OrderItem> orderItems,
  });

  Future<Either<Failure, Order>> updateOrderNegotiationType({
    required num orderId,
    required num negotiationTypeId,
  });
}
