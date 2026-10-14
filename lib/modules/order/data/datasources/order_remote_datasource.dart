// Dart imports:
import 'dart:convert';
import 'dart:typed_data';

// Package imports:
import 'package:app_jspecas/modules/order/data/models/simulate_order_shipping_model.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_filters.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_listing_filter.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_listing_sort.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/clearance/data/models/clearance_model.dart';
import 'package:app_jspecas/modules/order/data/models/order_header_model.dart';
import 'package:app_jspecas/modules/order/data/models/order_info_model.dart';
import 'package:app_jspecas/modules/order/data/models/order_item_model.dart';
import 'package:app_jspecas/modules/order/data/models/order_item_result_model.dart';
import 'package:app_jspecas/modules/order/data/models/order_listing_model.dart';
import 'package:app_jspecas/modules/order/data/models/order_model.dart';
import 'package:app_jspecas/modules/order/data/models/order_result_model.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products.dart';

abstract class OrderRemoteDataSource {
  Future<int> upsertOrderHeader({
    required OrderHeaderModel orderHeader,
    String? status,
    String? digitalOrigin,
    String? platform,
    required OrderWalletStage stage,
  });
  Future<OrderResultModel> confirmOrder({
    required int orderId,
  });
  Future<OrderModel> getOrder({
    required int id,
    required int pricingTableId,
    required int companyId,
  });
  Future<Either<List<ClearanceModel>, OrderItemResultModel>> upsertOrderItem({
    required OrderItemModel orderItem,
    required String pricingTableNumber,
    String? status,
  });
  Future<List<OrderListingModel>> getOrders({
    num? sellerId,
    num? customerId,
    required OrderFilters? filters,
    required SortField? sortField,
    required SortType? sortType,
    required String? search,
    int? page,
  });

  Future<List<OrderListingModel>> searchOrders({
    required String? sellerId,
    String? term,
    OrderListingFilter? filter,
    OrderListingSort? sort,
  });

  Future<OrderInfoModel> getOrderInfo({
    required num operationTypeId,
  });

  Future<void> deleteOrderItem({
    required int orderId,
    required int sequence,
  });
  Future<void> deleteOrder({
    required int orderId,
    required int operationType,
  });

  Future<OrderResultModel> initiateExternalUserOrder({
    required num sellerId,
    required num companyId,
    required num negotiationCompanyId,
    required num operationTypeId,
    required num customerId,
    required num pricingTableId,
    required num resultCenterId,
  });

  Future<void> downloadNfePdf({
    required num nfeId,
    required String savePath,
  });

  Future<Uint8List?> downloadNfePdfFile({
    required num nfeId,
  });

  Future<void> downloadOrderPdf({
    required int orderId,
    required String savePath,
  });
  Future<Uint8List?> downloadOrderPdfFile({
    required int orderId,
  });

  Future<void> downloadBoletoPdf({
    required String urlDownload,
    required String savePath,
  });
  Future<Uint8List?> downloadBoletoPdfFile({
    required String urlDownload,
  });

  Future<num> transformOrder({
    required OrderModel order,
    bool allowPartial = false,
    bool confirm = false,
  });

  Future<List<SimulateOrderShippingModel>> generateShippingOrder({
    required num orderId,
  });

  Future<void> selectShippingOrder({
    required num orderId,
    required num simulateId,
  });

  Future<OrderModel> updateOrderNegotiationType({
    required num orderId,
    required num negotiationTypeId,
  });
}

class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  final RestClient restClient;

  OrderRemoteDataSourceImpl({required this.restClient});

  @override
  Future<int> upsertOrderHeader({
    required OrderHeaderModel orderHeader,
    String? status,
    String? digitalOrigin,
    String? platform,
    required OrderWalletStage stage,
  }) async {
    final Map<String, dynamic> payload = {
      'cod_parc': orderHeader.customer?.id,
      'tipo_operacao': orderHeader.operation?.id,
      'dh_alter_operacao': orderHeader.operation?.date,
      'tipo_negociacao': orderHeader.negotiation?.negotiationId,
      'cod_vend': orderHeader.sellerId,
      'empresa': orderHeader.stockCompany?.id,
      'empresa_negociacao': orderHeader.company?.id,
      'natureza': orderHeader.origin?.id,
      'centro_resultado': orderHeader.resultCenter?.id,
      'tipo_saida': orderHeader.outputType?.value,
      'observacao_interna': orderHeader.internalObservation,
      'observacao_nota': orderHeader.observation,
      'cod_transportadora': orderHeader.orderShipping?.shippingCompany?.id,
      'cif_fob': orderHeader.orderShipping?.shippingOption?.value,
      'tipo_frete': orderHeader.orderShipping?.shippingType?.value,
      'valor_frete': orderHeader.orderShipping?.price,
    };

    if (orderHeader.id != null) {
      payload['nunota'] = orderHeader.id!;
    }

    payload['status_app'] = status ?? orderHeader.status;
    payload['app_origem'] = digitalOrigin ?? orderHeader.digitalOrigin;
    payload['app_plataforma'] = platform ?? orderHeader.platform;

    payload['etapa'] = stage.name;

    final response = await restClient.post(
      '/orders/upsert-order-header',
      body: payload,
    );

    return response['nunota'];
  }

  @override
  Future<OrderModel> getOrder({
    required int id,
    required int pricingTableId,
    required int companyId,
  }) async {
    Map<String, dynamic> queryParams = {
      'table': pricingTableId,
      'company': companyId,
    };
    final response = await restClient.get(
      '/v2/orders/$id',
      queryParameters: queryParams,
    );

    return OrderModel.fromJson(json: response);
  }

  @override
  Future<List<OrderListingModel>> getOrders({
    num? sellerId,
    num? customerId,
    OrderFilters? filters,
    required SortField? sortField,
    required SortType? sortType,
    required String? search,
    int? page,
  }) async {
    final queryParams = {
      'sellerId': sellerId,
      'customerId': customerId,
      'startDate': filters?.dateRange?.start != null
          ? Helpers.dateTimeToString(filters!.dateRange!.start)
          : null,
      'endDate': filters?.dateRange?.end != null
          ? Helpers.dateTimeToString(filters!.dateRange!.end)
          : null,
      'sort': sortType!.name.toLowerCase(),
      'sortField': sortField!.name.toLowerCase(),
      'status': filters?.status != null ? filters!.status.value : 'todos',
      'top': filters?.operation != null
          ? filters!.operation!.id.toString()
          : 'todas',
      'company':
          filters?.company != null ? filters!.company!.id.toString() : '0',
      'customer':
          filters?.customer != null ? filters!.customer!.id.toString() : '0',
      'search': search,
      'page': page,
    };

    final response = await restClient.get(
      '/orders',
      queryParameters: queryParams,
    );

    final responseList = response as List;

    return responseList
        .map(
          (order) => OrderListingModel.fromJson(json: order),
        )
        .toList();
  }

  @override
  Future<Either<List<ClearanceModel>, OrderItemResultModel>> upsertOrderItem({
    required OrderItemModel orderItem,
    required String pricingTableNumber,
    String? status,
  }) async {
    final payload = {
      "codprod": orderItem.product.id,
      "sequencia": orderItem.sequence ?? "",
      "qtdneg": orderItem.quantity,
      "vlrunit": orderItem.price,
      "vlrtot": orderItem.totalPrice,
      "codvol": orderItem.product.physicalCharacteristics?.unit,
      "vlrdesc": orderItem.discountValue,
      "percdesc": orderItem.discountPercentage,
      //TODO: local origin dinamico de acordo com escolha do usuário.
      "codlocalorig": orderItem.product.filialStorage?.firstOrNull?.locationId,
      "nutabpreco": pricingTableNumber,
    };

    if (status != null) {
      payload['status_app'] = status;
    }

    final response = await restClient.post(
      '/orders/${orderItem.orderId}/item',
      body: payload,
    );

    if (jsonEncode(response).contains('chave')) {
      final clearances = response as List;

      return Left(
        clearances
            .map(
              (clearance) => ClearanceModel.fromJson(json: clearance),
            )
            .toList(),
      );
    }

    return Right(
      OrderItemResultModel.fromJson(json: response),
    );
  }

  @override
  Future<void> deleteOrderItem({
    required int orderId,
    required int sequence,
  }) async {
    await restClient.delete('/orders/$orderId/item/delete/$sequence');
  }

  @override
  Future<void> deleteOrder(
      {required int orderId, required int operationType}) async {
    final queryParams = {
      'operation_type': operationType,
    };

    await restClient.delete('/orders/$orderId', queryParameters: queryParams);
  }

  @override
  Future<OrderInfoModel> getOrderInfo({required num operationTypeId}) async {
    final queryParams = {
      'operationTypeId': operationTypeId,
    };

    final response = await restClient.get(
      '/orders/info',
      queryParameters: queryParams,
    );

    return OrderInfoModel.fromJson(json: response);
  }

  @override
  Future<OrderResultModel> confirmOrder({required int orderId}) async {
    final response = await restClient.post(
      '/orders/$orderId/confirm',
    );

    return OrderResultModel.fromJson(json: response);
  }

  @override
  Future<void> downloadOrderPdf({
    required int orderId,
    required String savePath,
  }) async {
    await restClient.download(
      '/orders/$orderId/pdf',
      savePath: savePath,
    );
  }

  @override
  Future<void> downloadNfePdf({
    required num nfeId,
    required String savePath,
  }) async {
    await restClient.download(
      '/orders/$nfeId/nfe',
      savePath: savePath,
    );
  }

  @override
  Future<Uint8List?> downloadNfePdfFile({
    required num nfeId,
  }) async {
    final response = await restClient.downloadList(
      '/orders/$nfeId/nfe',
    );
    if (response.data != null) {
      final pdfData = Uint8List.fromList(response.data!);
      return pdfData;
    } else {
      return null;
    }
  }

  @override
  Future<void> downloadBoletoPdf({
    required String urlDownload,
    required String savePath,
  }) async {
    await restClient.download(
      urlDownload,
      savePath: savePath,
    );
  }

  @override
  Future<List<OrderListingModel>> searchOrders({
    required String? sellerId,
    String? term,
    OrderListingFilter? filter,
    OrderListingSort? sort,
  }) async {
    final queryParams = {
      'sellerId': sellerId,
      'startDate': Helpers.dateTimeToString(filter!.startDate!),
      'endDate': Helpers.dateTimeToString(filter.endDate!),
      'sort': sort?.sortFieldType?.name.toLowerCase(),
      'sortField': sort?.sortField?.name.toLowerCase(),
      'status': filter.status,
      'top': filter.top,
      'company': filter.company,
    };

    final response = await restClient.get(
      '/orders',
      queryParameters: queryParams,
    );

    final responseList = response as List;

    return responseList
        .map(
          (order) => OrderListingModel.fromJson(json: order),
        )
        .toList();
  }

  @override
  Future<OrderResultModel> initiateExternalUserOrder({
    required num sellerId,
    required num companyId,
    required num negotiationCompanyId,
    required num operationTypeId,
    required num customerId,
    required num pricingTableId,
    required num resultCenterId,
  }) async {
    final payload = {
      'sellerId': sellerId,
      'companyId': companyId,
      'negotiationCompanyId': negotiationCompanyId,
      'operationTypeId': operationTypeId,
      'customerId': customerId,
      'table': pricingTableId,
      'resultCenter': resultCenterId,
    };

    final response = await restClient.post(
      '/orders/initiate-customer-order',
      body: payload,
    );

    return OrderResultModel.fromJson(json: response);
  }

  @override
  Future<Uint8List?> downloadOrderPdfFile({
    required int orderId,
  }) async {
    final response = await restClient.downloadList(
      '/orders/$orderId/pdf',
    );
    if (response.data != null) {
      final pdfData = Uint8List.fromList(response.data!);
      return pdfData;
    } else {
      return null;
    }
  }

  @override
  Future<Uint8List?> downloadBoletoPdfFile({
    required String urlDownload,
  }) async {
    final response = await restClient.downloadList(
      urlDownload,
    );
    if (response.data != null) {
      final pdfData = Uint8List.fromList(response.data!);
      return pdfData;
    } else {
      return null;
    }
  }

  @override
  Future<num> transformOrder({
    required OrderModel order,
    bool allowPartial = false,
    bool confirm = false,
  }) async {
    final payload = {
      'codtipoper': order.orderHeader.operation?.id,
      'faturarTodosItens': !allowPartial,
      'confirmar': confirm,
    };

    if (allowPartial) {
      payload['itens'] = order.items
          .map((item) => {
                'QTDFAT': item.quantity,
                'SEQUENCIA': item.sequence,
              })
          .toList();
    }

    final response = await restClient.post(
      '/orders/${order.orderHeader.id}/transform',
      body: payload,
    );

    return num.parse(response['nunota'].toString());
  }

  @override
  Future<List<SimulateOrderShippingModel>> generateShippingOrder({
    required num orderId,
  }) async {
    final body = {
      'nunota': orderId,
    };

    final response = await restClient.post(
      '/shipping/create',
      body: body,
    );

    final responseList = response as List;

    final shippingList = responseList
        .map(
          (shippingSimulate) =>
              SimulateOrderShippingModel.fromJson(shippingSimulate),
        )
        .toList();

    return shippingList;
  }

  @override
  Future<void> selectShippingOrder({
    required num orderId,
    required num simulateId,
  }) async {
    final payload = {
      'nunota': orderId,
      'cotid': simulateId,
    };

    await restClient.post(
      '/shipping/select',
      queryParameters: payload,
    );
  }

  @override
  Future<OrderModel> updateOrderNegotiationType({
    required num orderId,
    required num negotiationTypeId,
  }) async {
    final response = await restClient.put(
      '/orders/$orderId/negotiation/$negotiationTypeId',
    );

    return OrderModel.fromJson(json: response);
  }
}
