// Package imports:

import 'dart:developer';

import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/address/domain/entities/address.dart';
import 'package:app_jspecas/modules/order/domain/entities/simulate_order_shipping.dart';
import 'package:app_jspecas/modules/order/domain/usecases/generate_shipping_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/select_shipping_order.dart';
import 'package:app_jspecas/modules/order/modules/output_type/data/models/output_type_model.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_shipping/order_shipping_state.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/shipping/card_shipping.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

class OrderShippingCubit extends Cubit<OrderShippingState> {
  late final GenerateShippingOrder _generateShippingOrder;
  late final SelectShippingOrder _selectShippingOrder;

  final List<SimulateOrderShipping> _listSimulatedShipping = [];
  SimulateOrderShipping? _selectSimulateOrderShipping;

  OrderShippingCubit({
    required GenerateShippingOrder generateShippingOrder,
    required SelectShippingOrder selectShippingOrder,
  }) : super(OrderShippingInitial()) {
    _generateShippingOrder = generateShippingOrder;
    _selectShippingOrder = selectShippingOrder;
  }

  List<SimulateOrderShipping> get listSimulatedShipping =>
      _listSimulatedShipping;

  SimulateOrderShipping? get selectSimulateOrderShipping =>
      _selectSimulateOrderShipping;

  bool isSelectShipping(SimulateOrderShipping simulateSelect) {
    return simulateSelect.simulateId ==
            _selectSimulateOrderShipping?.simulateId ||
        ((simulateSelect.isOwnShipping ?? false) &&
            getIt<OrderWalletCubit>().order?.orderHeader.outputType?.value ==
                'Entrega');
  }

  TypeShipping? get pickupStoreSelected {
    final walletCubit = getIt<OrderWalletCubit>();
    switch (walletCubit.order?.orderHeader.outputType?.value) {
      case 'Retirada':
        return TypeShipping.pickupStore;

      case 'T' || 'Entrega':
        return TypeShipping.delivery;
      default:
        return null;
    }
  }

  Address? stockCompanyAddress;

  Future<void> setToPickUp() async {
    emit(
      OrderShippingLoading(),
    );
    final walletCubit = getIt<OrderWalletCubit>();
    if (pickupStoreSelected == TypeShipping.pickupStore) {
      emit(
        OrderShippingLoaded(
          listSimulatedShipping: _listSimulatedShipping,
          selectedSimulatedShipping: _selectSimulateOrderShipping,
          stockCompanyAddress: stockCompanyAddress,
        ),
      );
      return;
    }
    walletCubit.order?.orderHeader.orderShipping?.shippingCompany = null;
    await walletCubit.setOutputType(
      outputType: walletCubit.outputTypes.firstWhere(
        (outputType) => outputType.value == 'Retirada',
        orElse: () => const OutputTypeModel(
          name: 'Retirada',
          value: 'Retirada',
        ),
      ),
    );

    _selectSimulateOrderShipping = null;

    stockCompanyAddress ??= await walletCubit.searchAddressStockCompany();

    await walletCubit.loadOrder();

    emit(
      OrderShippingLoaded(
        listSimulatedShipping: _listSimulatedShipping,
        selectedSimulatedShipping: _selectSimulateOrderShipping,
        stockCompanyAddress: stockCompanyAddress,
      ),
    );
  }

  Future<void> setToDelivery() async {
    emit(
      OrderShippingLoading(),
    );
    final walletCubit = getIt<OrderWalletCubit>();

    if (pickupStoreSelected != TypeShipping.delivery) {
      await walletCubit.setOutputType(
        outputType: walletCubit.outputTypes.firstWhere(
          (outputType) => outputType.value == 'T',
          orElse: () =>
              const OutputTypeModel(name: 'Transportadora', value: 'T'),
        ),
      );
    }

    await generateSimulateShipping();

    emit(
      OrderShippingLoaded(
        listSimulatedShipping: _listSimulatedShipping,
        selectedSimulatedShipping: _selectSimulateOrderShipping,
        stockCompanyAddress: stockCompanyAddress,
      ),
    );
  }

  Future<void> selectToJsDelivery() async {
    emit(
      OrderShippingLoading(),
    );

    final walletCubit = getIt<OrderWalletCubit>();

    await walletCubit.clearShippingOptions();
    await walletCubit.setOutputType(
      outputType: walletCubit.outputTypes.firstWhere(
        (outputType) => outputType.value == 'Entrega',
        orElse: () => const OutputTypeModel(name: 'Entrega', value: 'Entrega'),
      ),
    );

    await walletCubit.loadOrder(refresh: true);

    emit(
      OrderShippingLoaded(
        listSimulatedShipping: _listSimulatedShipping,
        selectedSimulatedShipping: _selectSimulateOrderShipping,
        stockCompanyAddress: stockCompanyAddress,
      ),
    );
  }

  Future<void> searchAddressStockCompany() async {
    emit(
      OrderShippingLoading(),
    );
    final walletCubit = getIt<OrderWalletCubit>();

    stockCompanyAddress ??= await walletCubit.searchAddressStockCompany();

    emit(
      OrderShippingLoaded(
        listSimulatedShipping: _listSimulatedShipping,
        selectedSimulatedShipping: _selectSimulateOrderShipping,
        stockCompanyAddress: stockCompanyAddress,
      ),
    );
  }

  Future<bool> setSimulateSelected({
    required SimulateOrderShipping? simulateShipping,
    bool isReselectShipping = false,
  }) async {
    emit(
      OrderShippingLoading(),
    );
    final walletCubit = getIt<OrderWalletCubit>();

    if (!isReselectShipping) {
      _selectSimulateOrderShipping = simulateShipping;
    } else if (_selectSimulateOrderShipping == null) {
      emit(
        OrderShippingLoaded(
          listSimulatedShipping: _listSimulatedShipping,
          selectedSimulatedShipping: _selectSimulateOrderShipping,
          stockCompanyAddress: stockCompanyAddress,
        ),
      );
      return false;
    }

    if (_selectSimulateOrderShipping?.isOwnShipping ?? false) {
      if (!isReselectShipping) {
        await selectToJsDelivery();
      }
    } else {
      await walletCubit.setOutputType(
        outputType: walletCubit.outputTypes.firstWhere(
          (outputType) => outputType.value == 'T',
          orElse: () =>
              const OutputTypeModel(name: 'Transportadora', value: 'T'),
        ),
      );

      final responseSelect = await _selectShippingOrder(
        SelectShippingOrderParams(
          orderId: walletCubit.order?.orderHeader.id ??
              walletCubit.activeOrder?.id ??
              0,
          simulateId: _selectSimulateOrderShipping?.simulateId ?? 0,
        ),
      );

      responseSelect.fold(
        (failure) {
          emit(
            OrderShippingError(
              title: Helpers.mapFailureToTitle(failure),
              message: Helpers.mapFailureToMessage(failure),
            ),
          );
          return false;
        },
        (shippings) {
          walletCubit.loadOrder();
        },
      );
    }

    emit(
      OrderShippingLoaded(
        listSimulatedShipping: _listSimulatedShipping,
        selectedSimulatedShipping: _selectSimulateOrderShipping,
        stockCompanyAddress: stockCompanyAddress,
      ),
    );
    return true;
  }

  Future<void> generateSimulateShipping() async {
    emit(
      OrderShippingLoading(),
    );
    _selectSimulateOrderShipping = null;

    final walletCubit = getIt<OrderWalletCubit>();

    if (pickupStoreSelected == TypeShipping.pickupStore) {
      emit(
        OrderShippingLoaded(
          listSimulatedShipping: _listSimulatedShipping,
          selectedSimulatedShipping: _selectSimulateOrderShipping,
          stockCompanyAddress: stockCompanyAddress,
        ),
      );
      return;
    }

    final simulateOrderShipping = await _generateShippingOrder(
      GenerateShippingOrderParams(
        orderId: walletCubit.order?.orderHeader.id ??
            walletCubit.activeOrder?.id ??
            0,
      ),
    );
    simulateOrderShipping.fold(
      (failure) {
        _listSimulatedShipping.clear();
        log('error in generateSimulateShipping');
      },
      (shippings) {
        _listSimulatedShipping.clear();
        _listSimulatedShipping.addAll(shippings);

        final shippingCompanyId =
            walletCubit.order?.orderHeader.orderShipping?.shippingCompany?.id;
        final shippingPrice =
            walletCubit.order?.orderHeader.orderShipping?.price;

        for (final shipping in _listSimulatedShipping) {
          if (getIt<OrderWalletCubit>().order?.orderHeader.outputType?.value ==
                  'Entrega' &&
              shippingPrice?.round() == shipping.price.round()) {
            _selectSimulateOrderShipping = shipping;
            break;
          }

          if (shipping.companyShipping.id == shippingCompanyId &&
              shipping.price.round() == shippingPrice?.round()) {
            _selectSimulateOrderShipping = shipping;
            break;
          }
        }
      },
    );

    emit(
      OrderShippingLoaded(
        listSimulatedShipping: _listSimulatedShipping,
        selectedSimulatedShipping: _selectSimulateOrderShipping,
        stockCompanyAddress: stockCompanyAddress,
      ),
    );
  }
}
