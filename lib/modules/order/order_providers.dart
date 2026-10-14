// Package imports:
import 'package:app_jspecas/modules/order/presentation/bloc/order_shipping/order_shipping_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_transform/order_transform_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order/order_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_header/order_header_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_cubit.dart';

class OrderProviders {
  static final all = [
    BlocProvider<OrderWalletCubit>(
      create: (context) => getIt(),
    ),
    BlocProvider<OrderHeaderCubit>(
      create: (context) => getIt(),
    ),
    BlocProvider<OrdersCubit>(
      create: (context) => getIt(),
    ),
    BlocProvider<OrderCubit>(
      create: (context) => getIt(),
    ),
    BlocProvider<OrderTransformCubit>(
      create: (context) => getIt(),
    ),
    BlocProvider<OrderShippingCubit>(
      create: (context) => getIt(),
    ),
  ];
}
