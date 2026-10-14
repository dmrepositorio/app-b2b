// Dart imports:
import 'dart:developer';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flash/flash_helper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_selector/customer_selector_cubit.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_selector/customer_selector_states.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_indicator/widgets/customer_indicator_icon.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_indicator/widgets/customer_indicator_text.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_selector.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';

class CustomerIndicator extends StatefulWidget {
  const CustomerIndicator({super.key});

  @override
  State<CustomerIndicator> createState() => _CustomerIndicatorState();
}

class _CustomerIndicatorState extends State<CustomerIndicator> {
  late final CustomerSelectorCubit cubit;
  late final GoRouter router;
  late final OrderWalletCubit orderWalletCubit;

  @override
  void initState() {
    super.initState();
    router = getIt<GoRouter>();
  }

  @override
  void didChangeDependencies() async {
    super.didChangeDependencies();
    cubit = context.read<CustomerSelectorCubit>();
    orderWalletCubit = context.read<OrderWalletCubit>();

    if (cubit.state is CustomerSelectorInitial) {
      await cubit.loadShippingOptions();
      cubit.retrieveShippingOption();
      cubit.retrieveCustomer();
      // await orderWalletCubit.initOrder();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CustomerSelectorCubit, CustomerSelectorState>(
      listener: (context, state) async {
        if (state is CustomerSelectorError) {
          context.showFlash<bool>(
            duration: const Duration(seconds: 10),
            builder: (context, controller) {
              return CustomBar(
                title: state.title,
                message: state.message,
                icon: Icons.warning_amber_rounded,
                controller: controller,
              );
            },
          );
        }
        if (state is CustomerSelectorWarning) {
          context.showFlash<bool>(
            duration: const Duration(seconds: 10),
            builder: (context, controller) {
              return CustomBar(
                title: state.title,
                message: state.message,
                icon: Icons.warning_amber_rounded,
                controller: controller,
              );
            },
          );
        }
      },
      builder: (context, state) {
        final path = router.routerDelegate.currentConfiguration.uri.path;
        log('CustomerIndicator state: ${state.runtimeType} - customer: ${cubit.customer?.name} - shippingOption: ${cubit.shippingOption?.name}');
        if (!cubit.isShowingModal && state is! CustomerSelectorLoading) {
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            if (path == '/menu' ||
                path == '/signIn' ||
                cubit.customer != null ||
                cubit.shippingOption != null) {
              return;
            }

            log('Displaying CustomerSelector path: $path');
            cubit.setIsShowingModal();
            await showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              isDismissible: false,
              enableDrag: false,
              builder: (context) => const PopScope(
                canPop: false,
                child: CustomerSelector(
                  showDragHandle: false,
                ),
              ),
            ).then((value) async {
              // await orderWalletCubit.initOrder();
              cubit.setIsShowingModal();
            });
          });
        }
        return GestureDetector(
          onTap: () async {
            if (cubit.shippingOptions.isEmpty) {
              cubit.loadShippingOptions();
            }
            await showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              isDismissible: true,
              enableDrag: true,
              builder: (context) => const CustomerSelector(),
            ).then((value) {
              //TODO: Apply this onClose logic to all modals
              if (cubit.didChangeShippingOption) {
                cubit.setShippingOption();
              }
            });
          },
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CustomerIndicatorText(
                state: state,
              ),
              const SizedBox(
                width: 8,
              ),
              CustomerIndicatorIcon(
                state: state,
              ),
            ],
          ),
        );
      },
    );
  }
}
