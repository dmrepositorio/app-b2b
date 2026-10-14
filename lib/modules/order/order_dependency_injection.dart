// Flutter imports:
import 'package:app_jspecas/modules/order/domain/usecases/get_boleto_pdf.dart';
import 'package:app_jspecas/modules/order/domain/usecases/generate_shipping_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/get_nfe_pdf.dart';
import 'package:app_jspecas/modules/order/domain/usecases/initiate_external_user_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/retrieve_active_order_items.dart';
import 'package:app_jspecas/modules/order/domain/usecases/retrieve_filters.dart';
import 'package:app_jspecas/modules/order/domain/usecases/save_filters_orders.dart';
import 'package:app_jspecas/modules/order/domain/usecases/select_shipping_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/transform_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/update_order_negotiation_type.dart';
import 'package:app_jspecas/modules/order/domain/usecases/upsert_active_order_items.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_shipping/order_shipping_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_transform/order_transform_cubit.dart';
import 'package:flutter/widgets.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/order/data/datasources/order_local_datasource.dart';
import 'package:app_jspecas/modules/order/data/datasources/order_remote_datasource.dart';
import 'package:app_jspecas/modules/order/data/repositories/order_repository_impl.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';
import 'package:app_jspecas/modules/order/domain/usecases/confirm_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/delete_active_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/delete_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/delete_order_item.dart';
import 'package:app_jspecas/modules/order/domain/usecases/get_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/get_order_info.dart';
import 'package:app_jspecas/modules/order/domain/usecases/get_order_pdf.dart';
import 'package:app_jspecas/modules/order/domain/usecases/get_orders.dart';
import 'package:app_jspecas/modules/order/domain/usecases/retrieve_active_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/retrieve_order_stage.dart';
import 'package:app_jspecas/modules/order/domain/usecases/save_active_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/update_order_stage.dart';
import 'package:app_jspecas/modules/order/domain/usecases/upsert_order_header.dart';
import 'package:app_jspecas/modules/order/domain/usecases/upsert_order_item.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order/order_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_header/order_header_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_cubit.dart';

class OrderDependencyInjection extends DependencyInjection {
  @override
  Future<void> inject() async {
    // * Repositories
    getIt.registerLazySingleton<OrderRepository>(
      () => OrderRepositoryImpl(
        localDataSource: getIt(),
        remoteDataSource: getIt(),
        localPricingTableDataSource: getIt(),
      ),
    );
    // * DataSources
    getIt.registerLazySingleton<OrderLocalDataSource>(
      () => OrderLocalDataSourceImpl(
        localClient: getIt(),
      ),
    );
    getIt.registerLazySingleton<OrderRemoteDataSource>(
      () => OrderRemoteDataSourceImpl(
        restClient: getIt(),
      ),
    );
    // * UseCases
    getIt.registerLazySingleton<UpsertOrderHeader>(
      () => UpsertOrderHeader(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<ConfirmOrder>(
      () => ConfirmOrder(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetOrderPdf>(
      () => GetOrderPdf(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<UpdateOrderStage>(
      () => UpdateOrderStage(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<RetrieveOrderStage>(
      () => RetrieveOrderStage(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetOrder>(
      () => GetOrder(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetOrders>(
      () => GetOrders(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetOrderInfo>(
      () => GetOrderInfo(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<DeleteOrder>(
      () => DeleteOrder(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<InitiateExternalUserOrder>(
      () => InitiateExternalUserOrder(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<TransformOrder>(
      () => TransformOrder(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<UpsertOrderItem>(
      () => UpsertOrderItem(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<DeleteOrderItem>(
      () => DeleteOrderItem(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<SaveActiveOrder>(
      () => SaveActiveOrder(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<SaveFilters>(
      () => SaveFilters(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<RetrieveFilters>(
      () => RetrieveFilters(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<DeleteActiveOrder>(
      () => DeleteActiveOrder(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<RetrieveActiveOrder>(
      () => RetrieveActiveOrder(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetBoletoPdf>(
      () => GetBoletoPdf(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GetNfePdf>(
      () => GetNfePdf(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<GenerateShippingOrder>(
      () => GenerateShippingOrder(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<SelectShippingOrder>(
      () => SelectShippingOrder(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<RetrieveActiveOrderItems>(
      () => RetrieveActiveOrderItems(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<UpsertActiveOrderItems>(
      () => UpsertActiveOrderItems(
        repository: getIt(),
      ),
    );
    getIt.registerLazySingleton<UpdateOrderNegotiationType>(
      () => UpdateOrderNegotiationType(
        repository: getIt(),
      ),
    );
    // * Cubits
    getIt.registerLazySingleton<OrderWalletCubit>(
      () => OrderWalletCubit(
        getOrder: getIt(),
        upsertOrderHeader: getIt(),
        upsertOrderItem: getIt(),
        confirmOrder: getIt(),
        deleteOrder: getIt(),
        deleteOrderItem: getIt(),
        getOrders: getIt(),
        getOrderInfo: getIt(),
        updateOrderStage: getIt(),
        saveActiveOrder: getIt(),
        retrieveOrderStage: getIt(),
        retrieveActiveOrder: getIt(),
        deleteActiveOrder: getIt(),
        getShippingCompanies: getIt(),
        retrieveCompany: getIt(),
        retrieveCustomer: getIt(),
        getUser: getIt(),
        searchProducts: getIt(),
        getCachedPricingTable: getIt(),
        getClearancesByOrderId: getIt(),
        initiateExternalUserOrder: getIt(),
        getCustomerIndicators: getIt(),
        getCustomerGraphIndicators: getIt(),
        getCustomerDebitFinance: getIt(),
        getBoletoPdf: getIt(),
        scrollController: ScrollController(),
        shippingFormKey: GlobalKey<FormState>(),
        userFormKey: GlobalKey<FormState>(),
        shippingCompanySearchController: TextEditingController(),
        shippingPriceController: TextEditingController(),
        subNegotiationSearchController: TextEditingController(),
        observationController: TextEditingController(),
        internalObservationController: TextEditingController(),
        draggableScrollableSheetController: DraggableScrollableController(),
        shippingPriceFocusNode: FocusNode(),
      ),
    );

    getIt.registerLazySingleton<OrderHeaderCubit>(
      () => OrderHeaderCubit(
        upsertOrderHeader: getIt(),
        retrieveCustomer: getIt(),
        getCompanies: getIt(),
        getOperations: getIt(),
        getOutputTypes: getIt(),
        getNegotiationsByOperationType: getIt(),
        getUser: getIt(),
        retrieveCompany: getIt(),
        formKey: GlobalKey<FormState>(),
        negotiationSearchController: TextEditingController(),
        saveActiveOrder: getIt(),
        saveFilters: getIt(),
        remoteConfig: getIt(),
      ),
    );

    getIt.registerLazySingleton<OrdersCubit>(
      () => OrdersCubit(
        getOrders: getIt(),
        getOrder: getIt(),
        getUser: getIt(),
        saveActiveOrder: getIt(),
        retrieveActiveOrder: getIt(),
        retrieveCustomer: getIt(),
        deleteOrder: getIt(),
        formKey: GlobalKey<FormState>(),
        getCompanies: getIt(),
        getOperations: getIt(),
        saveFilters: getIt(),
        retrieveFilters: getIt(),
        scrollController: ScrollController(),
      ),
    );

    getIt.registerLazySingleton<OrderCubit>(
      () => OrderCubit(
        getOrder: getIt(),
        deleteOrder: getIt(),
        retrieveActiveOrder: getIt(),
        retrieveCompany: getIt(),
        getCachedPricingTable: getIt(),
        getClearancesByOrderId: getIt(),
        getOrderPdf: getIt(),
        getNfePdf: getIt(),
      ),
    );

    getIt.registerLazySingleton<OrderTransformCubit>(
      () => OrderTransformCubit(
        getOrder: getIt(),
        retrieveCompany: getIt(),
        getCachedPricingTable: getIt(),
        transformOrder: getIt(),
      ),
    );
    getIt.registerLazySingleton<OrderShippingCubit>(
      () => OrderShippingCubit(
        generateShippingOrder: getIt(),
        selectShippingOrder: getIt(),
      ),
    );
  }
}
