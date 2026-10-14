// Package imports:
import 'package:app_jspecas/modules/order/domain/usecases/get_nfe_pdf.dart';
import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_filex/open_filex.dart';
import 'package:universal_html/html.dart' as html;

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/clearance/domain/entities/clearance.dart';
import 'package:app_jspecas/modules/clearance/domain/usecases/get_clearances_by_order_id.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/company/domain/usecases/retrieve_company.dart';
import 'package:app_jspecas/modules/order/domain/entities/active_order.dart';
import 'package:app_jspecas/modules/order/domain/entities/order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/delete_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/get_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/get_order_pdf.dart';
import 'package:app_jspecas/modules/order/domain/usecases/retrieve_active_order.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order/order_state.dart';
import 'package:app_jspecas/modules/princing_table/domain/entities/pricing_table.dart';
import 'package:app_jspecas/modules/princing_table/domain/usecases/get_cached_pricing_table.dart';

class OrderCubit extends Cubit<OrderState> {
  late final GetOrder _getOrder;
  late final DeleteOrder _deleteOrder;
  late final RetrieveActiveOrder _retrieveActiveOrder;
  late final RetrieveCompany _retrieveCompany;
  late final GetCachedPricingTable _getCachedPricingTable;
  late final GetClearancesByOrderId _getClearancesByOrderId;
  late final GetOrderPdf _getOrderPdf;
  late final GetNfePdf _getNfePdf;

  Order? _order;
  final List<Clearance> _clearances = [];

  OrderCubit({
    required GetOrder getOrder,
    required DeleteOrder deleteOrder,
    required RetrieveActiveOrder retrieveActiveOrder,
    required RetrieveCompany retrieveCompany,
    required GetCachedPricingTable getCachedPricingTable,
    required GetClearancesByOrderId getClearancesByOrderId,
    required GetOrderPdf getOrderPdf,
    required GetNfePdf getNfePdf,
  }) : super(OrderInitial()) {
    _getOrder = getOrder;
    _deleteOrder = deleteOrder;
    _retrieveActiveOrder = retrieveActiveOrder;
    _retrieveCompany = retrieveCompany;
    _getCachedPricingTable = getCachedPricingTable;
    _getClearancesByOrderId = getClearancesByOrderId;
    _getOrderPdf = getOrderPdf;
    _getNfePdf = getNfePdf;
  }

  ActiveOrder? get activeOrder =>
      _retrieveActiveOrder(NoParams()).getOrElse(() => null);

  Order? get order => _order;
  List<Clearance> get clearances => _clearances;
  Company? get company => _retrieveCompany(NoParams()).getOrElse(() => null);
  PricingTable? get pricingTable =>
      _getCachedPricingTable(NoParams()).fold((l) => null, (r) => r);

  Future<void> shareOrderPdf(int orderId) async {
    emit(OrderLoading());
    final result = await _getOrderPdf(GetOrderPdfParams(orderId: orderId));

    result.fold(
        (failure) => emit(OrderError(
              message: Helpers.mapFailureToMessage(failure),
            )), (pdf) async {
      if (!kIsWeb) {
        if (pdf.file.$1 != null) {
          OpenFilex.open(pdf.file.$1!);
        }
      } else {
        final blob = html.Blob([pdf.file.$2], 'application/pdf');
        final urlBlob = html.Url.createObjectUrlFromBlob(blob);

        html.AnchorElement(href: urlBlob)
          ..setAttribute("download", "$orderId.pdf")
          ..click();

        html.Url.revokeObjectUrl(urlBlob);
      }

      emit(
        OrderLoaded(
          order: order,
          activeOrder: activeOrder,
        ),
      );
    });
  }

  Future<void> sharePdfNfe({required num nfeId}) async {
    emit(OrderLoading());
    final result = await _getNfePdf(
      GetNfePdfParams(nfeId: nfeId),
    );

    result.fold(
      (failure) {
        emit(
          OrderError(
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (pdf) async {
        Helpers.sharePdf(
          dataPdf: pdf,
          fileName:
              "nfe_${(_order?.orderHeader.id ?? DateTime.now().microsecondsSinceEpoch).toInt()}.pdf",
        );
      },
    );

    emit(
      OrderLoaded(
        order: order,
        activeOrder: activeOrder,
      ),
    );
  }

  Future<void> loadOrder({
    int? orderId,
    int clearancesLength = 0,
    bool showMainLoader = true,
  }) async {
    emit(OrderLoading(showMainLoader: showMainLoader));

    if (orderId == null) {
      emit(
        OrderLoaded(
          order: null,
          activeOrder: activeOrder,
        ),
      );
      return;
    }

    if (company == null) {
      emit(
        OrderError(
          message: 'Nenhuma empresa encontrada.',
        ),
      );
      return;
    }

    if (pricingTable == null) {
      emit(
        OrderError(
          message: 'Nenhuma tabela de preços encontrada.',
        ),
      );
      return;
    }

    if (clearances.isNotEmpty) {
      _clearances.clear();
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
        OrderError(
          message: Helpers.mapFailureToMessage(failure),
        ),
      ),
      (order) async {
        _order = order;

        if (clearancesLength > 0) {
          await loadClearances();
        }

        emit(
          OrderLoaded(
            order: order,
            activeOrder: activeOrder,
          ),
        );
      },
    );
  }

  Future<void> loadClearances() async {
    emit(OrderLoading());

    if (_order?.orderHeader.id == null) {
      emit(
        OrderError(
          message: 'Pedido não encontrado.',
        ),
      );
      return;
    }

    final clearancesResult = await _getClearancesByOrderId(
      GetClearancesByOrderIdParams(
        orderId: _order!.orderHeader.id!,
      ),
    );

    clearancesResult.fold(
      (failure) => emit(
        OrderError(
          message: Helpers.mapFailureToMessage(failure),
        ),
      ),
      (clearances) {
        _clearances.clear();
        _clearances.addAll(clearances);
      },
    );
  }

  void deleteOrder({Function? onDelete}) async {
    emit(OrderLoading());

    if (_order?.orderHeader.id == null ||
        _order?.orderHeader.operation?.id == null) {
      emit(
        OrderError(
          message: 'Pedido não encontrado.',
        ),
      );
      return;
    }

    final deleteResult = await _deleteOrder(
      DeleteOrderParams(
        orderId: _order!.orderHeader.id!.toInt(),
        operationType: _order!.orderHeader.operation!.id.toInt(),
      ),
    );

    deleteResult.fold(
      (failure) => emit(
        OrderError(
          message: Helpers.mapFailureToMessage(failure),
        ),
      ),
      (_) {
        if (onDelete != null) {
          onDelete();
        }
        emit(OrderInitial());
      },
    );
  }
}
