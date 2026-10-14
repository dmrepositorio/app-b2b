// Package imports:

// Package imports:

import 'dart:io';

import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/data/models/order_filters_model.dart';
import 'package:app_jspecas/modules/order/data/models/order_model.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_filters.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_listing_sort.dart';
import 'package:app_jspecas/modules/order/domain/entities/simulate_order_shipping.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products.dart';
import 'package:dartz/dartz.dart' show Either, Right, Left;
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/clearance/domain/entities/clearance.dart';
import 'package:app_jspecas/modules/order/data/datasources/order_local_datasource.dart';
import 'package:app_jspecas/modules/order/data/datasources/order_remote_datasource.dart';
import 'package:app_jspecas/modules/order/data/models/active_order_model.dart';
import 'package:app_jspecas/modules/order/data/models/order_header_model.dart';
import 'package:app_jspecas/modules/order/data/models/order_item_model.dart';
import 'package:app_jspecas/modules/order/domain/entities/active_order.dart';
import 'package:app_jspecas/modules/order/domain/entities/order.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_header.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_info.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_item.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_item_result.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_listing.dart';
import 'package:app_jspecas/modules/order/domain/entities/data_pdf.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_result.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:app_jspecas/modules/princing_table/data/datasources/local_pricing_table_datasource.dart';

enum DigitalOrigin {
  ven,
  b2b,
}

extension SearchTypeExtension on DigitalOrigin {
  String get value {
    switch (this) {
      case DigitalOrigin.b2b:
        return 'B2B';
      default:
        return 'VEN';
    }
  }
}

class OrderRepositoryImpl implements OrderRepository {
  final OrderLocalDataSource localDataSource;
  final OrderRemoteDataSource remoteDataSource;
  final LocalPricingTableDataSource localPricingTableDataSource;

  OrderRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.localPricingTableDataSource,
  });

  @override
  Future<Either<Failure, int>> upsertOrderHeader({
    required OrderHeader orderHeader,
    String? status,
    String? digitalOrigin,
    String? platform,
    required OrderWalletStage stage,
  }) async {
    try {
      String? origin;

      if (getIt<MenuCubit>().user?.profile?.isB2B == true) {
        origin = DigitalOrigin.b2b.value;
      } else {
        origin = DigitalOrigin.ven.value;
      }

      final remoteOrderResult = await remoteDataSource.upsertOrderHeader(
        orderHeader: OrderHeaderModel.fromEntity(entity: orderHeader),
        status: status,
        digitalOrigin: origin,
        platform: kIsWeb ? 'web' : Platform.operatingSystem,
        stage: stage,
      );

      return Right(remoteOrderResult);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> updateOrderStage(
      {required OrderWalletStage stage}) async {
    try {
      final updateOrderStageResult = await localDataSource.updateOrderStage(
        stage: stage,
      );

      if (!updateOrderStageResult) {
        return Left(
          CacheFailure(
            title: 'Erro ao atualizar estágio do pedido',
            message: 'Nenhum pedido encontrado para ser atualizado',
          ),
        );
      }

      return const Right(null);
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Either<Failure, OrderWalletStage?> retrieveOrderStage() {
    try {
      final localOrderStage = localDataSource.retrieveOrderStage();

      return Right(localOrderStage);
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Order>> getOrder({
    required int id,
    required int pricingTableId,
    required int companyId,
  }) async {
    try {
      final order = await remoteDataSource.getOrder(
        id: id,
        pricingTableId: pricingTableId,
        companyId: companyId,
      );

      return Right(order);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<OrderListing>>> getOrders({
    num? sellerId,
    num? customerId,
    OrderFilters? filters,
    required SortField? sortField,
    required SortType? sortType,
    required String? search,
    int? page,
  }) async {
    try {
      final orders = await remoteDataSource.getOrders(
        sellerId: sellerId,
        customerId: customerId,
        filters: filters,
        sortField: sortField,
        sortType: sortType,
        search: search,
        page: page,
      );

      return Right(orders);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Either<Failure, ActiveOrder?> retrieveActiveOrder() {
    try {
      final activeOrder = localDataSource.retrieveActiveOrder();

      return Right(activeOrder);
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> saveActiveOrder(
      {required ActiveOrder activeOrder}) async {
    try {
      final saveActiveOrderResult = await localDataSource.saveActiveOrder(
        activeOrder: ActiveOrderModel.fromEntity(activeOrder: activeOrder),
      );

      if (!saveActiveOrderResult) {
        return Left(
          CacheFailure(
            title: 'Erro ao salvar pedido ativo',
            message: 'Nenhum pedido ativo encontrado para ser salvo',
          ),
        );
      }

      return const Right(null);
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> saveFilters({
    required OrderFilters filters,
  }) async {
    try {
      final saveFiltersResult = await localDataSource.saveFilters(
        filters: OrderFiltersModel.fromEntity(orderFilters: filters),
      );

      if (!saveFiltersResult) {
        return Left(
          CacheFailure(
            title: 'Erro ao salvar filtros',
            message: 'Nenhum filtro encontrado para ser salvo',
          ),
        );
      }

      return const Right(null);
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Either<Failure, OrderFiltersModel> retrieveFilters() {
    try {
      final filters = localDataSource.retrieveFilters();
      return Right(filters);
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> deleteActiveOrder() async {
    try {
      final deleteActiveOrderResult = await localDataSource.deleteActiveOrder();

      if (!deleteActiveOrderResult) {
        return Left(
          CacheFailure(
            title: 'Erro ao apagar pedido ativo',
            message: 'Nenhum pedido ativo encontrado para ser apagado',
          ),
        );
      }

      return const Right(null);
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Either<List<Clearance>, OrderItemResult>>>
      upsertOrderItem({
    required OrderItem orderItem,
    String? status,
  }) async {
    try {
      final upsertOrderItemResult = await remoteDataSource.upsertOrderItem(
        orderItem: OrderItemModel.fromEntity(entity: orderItem),
        pricingTableNumber:
            localPricingTableDataSource.getPricingTable().number,
        status: status,
      );

      return Right(upsertOrderItemResult);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> deleteOrderItem(
      {required int orderId, required int sequence}) async {
    try {
      await remoteDataSource.deleteOrderItem(
        orderId: orderId,
        sequence: sequence,
      );

      return const Right(null);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> deleteOrder(
      {required int orderId, required int operationType}) async {
    try {
      await remoteDataSource.deleteOrder(
        orderId: orderId,
        operationType: operationType,
      );

      final ActiveOrder? activeOrder = localDataSource.retrieveActiveOrder();

      if (activeOrder != null && activeOrder.id == orderId) {
        await localDataSource.deleteActiveOrder();
      }

      return const Right(null);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, OrderInfo>> getOrderInfo({
    required num operationTypeId,
  }) async {
    try {
      final orderInfo = await remoteDataSource.getOrderInfo(
        operationTypeId: operationTypeId,
      );

      return Right(orderInfo);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, OrderResult>> confirmOrder(
      {required int orderId}) async {
    try {
      final orderResult = await remoteDataSource.confirmOrder(
        orderId: orderId,
      );

      return Right(orderResult);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, DataPdf>> getOrderPdf({
    required int orderId,
  }) async {
    try {
      if (kIsWeb) {
        final pdfData =
            await remoteDataSource.downloadOrderPdfFile(orderId: orderId);

        if (pdfData != null) {
          return Right(DataPdf(file: (null, pdfData)));
        } else {
          return Left(
            UnexpectedFailure(
              message: 'Não foi possível gerar o PDF da nota solicitada',
            ),
          );
        }
      } else {
        final directory = await getApplicationDocumentsDirectory();
        final savePath = '${directory.path}/$orderId.pdf';

        await remoteDataSource.downloadOrderPdf(
          orderId: orderId,
          savePath: savePath,
        );

        final DataPdf file = DataPdf(file: (savePath, null));
        return Right(file);
      }
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, DataPdf>> getNfePdf({
    required num nfeId,
  }) async {
    try {
      if (kIsWeb) {
        final pdfData = await remoteDataSource.downloadNfePdfFile(nfeId: nfeId);

        if (pdfData != null) {
          return Right(DataPdf(file: (null, pdfData)));
        } else {
          return Left(
            UnexpectedFailure(
              message: 'Não foi possível gerar o PDF da nota solicitada',
            ),
          );
        }
      } else {
        final directory = await getApplicationDocumentsDirectory();
        final savePath = '${directory.path}/$nfeId.pdf';

        await remoteDataSource.downloadNfePdf(
          nfeId: nfeId,
          savePath: savePath,
        );

        final DataPdf file = DataPdf(file: (savePath, null));
        return Right(file);
      }
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, DataPdf>> getBoletoPdf({
    required String url,
    required int orderId,
  }) async {
    try {
      if (kIsWeb) {
        final pdfData =
            await remoteDataSource.downloadBoletoPdfFile(urlDownload: url);

        if (pdfData != null) {
          return Right(DataPdf(file: (null, pdfData)));
        } else {
          return Left(
            UnexpectedFailure(
              message: 'Não foi possível gerar o PDF da nota solicitada',
            ),
          );
        }
      } else {
        final directory = await getApplicationDocumentsDirectory();
        final savePath = '${directory.path}/$orderId.pdf';

        await remoteDataSource.downloadBoletoPdf(
          urlDownload: url,
          savePath: savePath,
        );

        final DataPdf file = DataPdf(file: (savePath, null));
        return Right(file);
      }
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, OrderResult>> initiateExternalUserOrder({
    required num sellerId,
    required num companyId,
    required num negotiationCompanyId,
    required num operationTypeId,
    required num customerId,
    required num pricingTableId,
    required num resultCenterId,
  }) async {
    try {
      final orderResult = await remoteDataSource.initiateExternalUserOrder(
        sellerId: sellerId,
        companyId: companyId,
        negotiationCompanyId: negotiationCompanyId,
        operationTypeId: operationTypeId,
        customerId: customerId,
        pricingTableId: pricingTableId,
        resultCenterId: resultCenterId,
      );

      return Right(orderResult);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, num>> transformOrder({
    required Order order,
    bool allowPartial = false,
    bool confirm = false,
  }) async {
    try {
      final transformedOrder = await remoteDataSource.transformOrder(
        order: OrderModel.fromEntity(order: order),
        allowPartial: allowPartial,
        confirm: confirm,
      );

      return Right(transformedOrder);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<SimulateOrderShipping>>> generateShippingOrder({
    required num orderId,
  }) async {
    try {
      final generateShipping = await remoteDataSource.generateShippingOrder(
        orderId: orderId,
      );

      return Right(generateShipping);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> selectShippingOrder({
    required num orderId,
    required num simulateId,
  }) async {
    try {
      await remoteDataSource.selectShippingOrder(
        orderId: orderId,
        simulateId: simulateId,
      );

      return const Right(null);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Order>> updateOrderNegotiationType({
    required num orderId,
    required num negotiationTypeId,
  }) async {
    try {
      final order = await remoteDataSource.updateOrderNegotiationType(
        orderId: orderId,
        negotiationTypeId: negotiationTypeId,
      );

      return Right(order);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          statusCode: e.statusCode,
          title: e.title,
          message: e.message,
          show: e.show,
          traceId: e.traceId,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Either<Failure, List<OrderItem>> retrieveActiveOrderItems() {
    try {
      final orderItems = localDataSource.retrieveActiveOrderItems();

      return Right(orderItems);
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> upsertActiveOrderItems({
    required List<OrderItem> orderItems,
  }) async {
    try {
      final upsertActiveOrderItemsResult =
          await localDataSource.upsertActiveOrderItems(
        orderItems: orderItems
            .map((e) => OrderItemModel.fromEntity(entity: e))
            .toList(),
      );

      if (!upsertActiveOrderItemsResult) {
        return Left(
          CacheFailure(
            title: 'Erro ao salvar itens do pedido ativo',
            message: 'Nenhum item encontrado para ser salvo',
          ),
        );
      }

      return const Right(null);
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }
}
