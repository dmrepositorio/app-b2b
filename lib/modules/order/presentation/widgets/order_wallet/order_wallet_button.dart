// Flutter imports:

// Flutter imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flash/flash_helper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:app_jspecas/core/routes/app_router.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_cubit.dart';

class OrderWalletButton extends StatefulWidget {
  final bool shoudReplace;

  const OrderWalletButton({
    super.key,
    this.shoudReplace = false,
  });

  @override
  State<OrderWalletButton> createState() => _OrderWalletButtonState();
}

class _OrderWalletButtonState extends State<OrderWalletButton> {
  late final OrderWalletCubit orderWalletCubit;
  late final OrdersCubit ordersCubit;

  @override
  void initState() {
    super.initState();
    orderWalletCubit = context.read<OrderWalletCubit>();
    ordersCubit = context.read<OrdersCubit>();
  }

  @override
  Widget build(BuildContext context) {
    final router = GoRouter.of(context);
    return BlocConsumer<OrderWalletCubit, OrderWalletState>(
      listener: (context, state) {
        if (state is OrderWalletError && !orderWalletCubit.isShowingError) {
          orderWalletCubit.toggleError(shouldToggle: true);
          context
              .showFlash<bool>(
                duration: const Duration(seconds: 10),
                builder: (context, controller) {
                  return CustomBar(
                    title: state.title,
                    message: state.message,
                    icon: Icons.warning_amber_rounded,
                    controller: controller,
                  );
                },
              )
              .then(
                  (value) => orderWalletCubit.toggleError(shouldToggle: false));
        }
      },
      builder: (context, state) {
        return Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              onPressed: () async {
                //check if already in order wallet screen with regex to match orders/19955239/wallet

                if (Helpers.getCurrentUrlPath(context)
                    .contains(RegExp(r'orders/\d+/wallet'))) {
                  return;
                }

                // orderWalletCubit.loadOrders();

                if (widget.shoudReplace) {
                  router.pushRouteReplacement(
                    AppRoutes.orderWallet,
                    pathParameters: {
                      'id': orderWalletCubit.activeOrder?.id.toString() ?? '',
                    },
                  );
                  return;
                }

                router.pushRoute(
                  AppRoutes.orderWallet,
                  pathParameters: {
                    'id': orderWalletCubit.activeOrder?.id.toString() ?? '',
                  },
                );

                // router.pushNamed(
                //   AppRoutes.orderWallet.name,
                //   pathParameters: {
                //     'id': orderWalletCubit.activeOrder?.id.toString() ?? '',
                //   },
                // );
              },
              icon: Icon(
                (getIt<MenuCubit>().user?.profile?.isB2B ?? false)
                    ? Icons.shopping_cart_outlined
                    : Icons.account_balance_wallet_outlined,
                color: Theme.of(context).colorScheme.primary,
                size: 30,
              ),
            ),
            if ((orderWalletCubit.order?.items != null &&
                    orderWalletCubit.order?.items.isNotEmpty == true &&
                    orderWalletCubit.activeOrder != null) ||
                (state is OrderWalletLoading))
              Positioned(
                top: 2,
                right: 2,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: state is OrderWalletLoading
                        ? SizedBox(
                            width: 10,
                            height: 10,
                            child: CircularProgressIndicator(
                              color: Theme.of(context).colorScheme.surface,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(orderWalletCubit.productsLength.toString(),
                            // style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            //   color: Theme.of(context).colorScheme.surface,
                            //   fontSize: 13,
                            // ),
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .copyWith(
                                  color: Theme.of(context).colorScheme.surface,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'HelveticaNeue',
                                )),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
