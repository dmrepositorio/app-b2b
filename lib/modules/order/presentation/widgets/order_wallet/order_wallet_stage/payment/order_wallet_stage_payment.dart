import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_debit_info_widget.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:checkout/module/status_payment/presentation/pages/status_payment_page.dart';
import 'package:flash/flash_helper.dart';

import 'package:flutter/material.dart';
import 'package:checkout/module/payments/presentation/pages/payments_select_page.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:jslabs_theme/widgets/primitives/base_error_refresh_display.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';

class OrderWalletStagePayment extends StatefulWidget {
  const OrderWalletStagePayment({super.key});

  @override
  State<OrderWalletStagePayment> createState() =>
      _OrderWalletStagePaymentState();
}

class _OrderWalletStagePaymentState extends State<OrderWalletStagePayment> {
  late final OrderWalletCubit cubit;

  @override
  void initState() {
    cubit = context.read<OrderWalletCubit>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrderWalletCubit, OrderWalletState>(
      builder: (context, state) {
        if (state is OrderWalletLoading) {
          return const SizedBox.shrink();
        }

        if ((cubit.order?.orderHeader.isInProgress ?? false) &&
            (state is OrderWalletError ||
                cubit.paymentSafeLinkEntryModel == null)) {
          return BaseErrorRefreshDisplay(
            backgroundColor: Theme.of(context).colorScheme.surfaceDim,
            message: 'Falha ao carregar dados de pagamento',
            onConfirm: () async {
              await cubit.loadOrder(
                orderId: cubit.activeOrder?.id,
              );
            },
          );
        }

        if (((cubit.order?.orderHeader.isPendingPayment ?? false) ||
                (cubit.order?.orderHeader.isFuturePayment ?? false) ||
                (cubit.order?.orderHeader.isPendingConfirmation ?? false) ||
                (cubit.order?.orderHeader.isPaid ?? false)) ||
            (cubit.order?.orderHeader.isPaymentFailed ?? false)) {
          return Column(
            children: [
              if ((state is! OrderWalletLoading) &&
                  MaterialTheme.isCompactScreen(context))
                const CustomerDebitInfoWidget(),
              StatusPaymentPage(
                orderId: (cubit.order?.orderHeader.id ?? 00).toInt(),
                customerName: cubit.order?.orderHeader.customer?.name ?? '',
                storeName: cubit.order?.orderHeader.company?.fantasyName ?? '',
                onPaymentPaid: (isPaid) {
                  if (isPaid) {
                    cubit.onPaymentPaid();
                  }
                },
                onPaymentFailed: () {
                  cubit.onFailedPayment();
                },
                onAccessPagePayment: (url) {
                  cubit.onRequestOpenPaymentUrl(url);
                },
                onDownloadRequest: (urlDownload) async {
                  await cubit.sharePdfBoletoPDF(urlDownload);
                },
              ),
            ],
          );
        } else {
          return Column(
            children: [
              if ((state is! OrderWalletLoading) &&
                  MaterialTheme.isCompactScreen(context))
                const CustomerDebitInfoWidget(),
              PaymentsSelectPage(
                paymentSafeLinkEntry: cubit.paymentSafeLinkEntryModel!,
                isB2b: getIt<MenuCubit>().user?.profile?.isB2B ?? false,
                onSuccessCreateLink: (value) {
                  cubit.onCreateLinkPayment(value);
                },
                onFailureCreateLink: (value) {
                  context.showFlash<bool>(
                    duration: const Duration(seconds: 10),
                    builder: (context, controller) {
                      return CustomBar(
                        message: value,
                        icon: Icons.warning_amber_rounded,
                        controller: controller,
                      );
                    },
                  );
                },
              ),
            ],
          );
        }
      },
    );
  }
}
