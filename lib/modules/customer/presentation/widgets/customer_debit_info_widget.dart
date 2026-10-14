import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer_debit_finance.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:jslabs_theme/widgets/primitives/base_card.dart';
import 'package:jslabs_theme/widgets/primitives/base_circular_loading_indicator.dart';

class CustomerDebitInfoWidget extends StatefulWidget {
  const CustomerDebitInfoWidget({super.key});

  @override
  CustomerDebitInfoWidgetState createState() => CustomerDebitInfoWidgetState();
}

class CustomerDebitInfoWidgetState extends State<CustomerDebitInfoWidget> {
  bool isExpanded = false;
  late final OrderWalletCubit walletCubit;
  CustomerDebitFinance? _customerDebitFinance;

  @override
  void initState() {
    walletCubit = getIt<OrderWalletCubit>();
    super.initState();
  }

  @override
  void didChangeDependencies() async {
    if (!(getIt<MenuCubit>().user?.profile?.isB2B ?? true)) {
      final customerDebit = await walletCubit.searchCustomerHasDebit();

      setState(() {
        _customerDebitFinance = customerDebit;
      });
    }

    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return _customerDebitFinance != null &&
            _customerDebitFinance!.hasDebitFinance &&
            !(walletCubit.order?.orderHeader.isConfirmedBySystem ?? false) &&
            !(getIt<MenuCubit>().user?.profile?.isB2B ?? false)
        ? MaterialTheme.isCompactScreen(context)
            ? Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      isExpanded = !isExpanded;
                    });
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                        width: isExpanded
                            ? MediaQuery.of(context).size.width * 0.89
                            : 230,
                        height: isExpanded ? 160 : 35,
                        alignment: isExpanded
                            ? Alignment.centerRight
                            : Alignment.center,
                        child: isExpanded
                            ? BaseCard(
                                borderColor:
                                    Theme.of(context).colorScheme.error,
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.info_outline_rounded,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .error,
                                        ),
                                        const Gap(8),
                                        Text(
                                          'Informação',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium,
                                        ),
                                      ],
                                    ),
                                    const Gap(14),
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            'Cliente ${walletCubit.order?.orderHeader.customer?.name} está com inadimplência em seu cadastro, verifique antes de confirmar.',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium,
                                          ),
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.info_outline_rounded,
                                    size: 30,
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                  const Gap(6),
                                  Text(
                                    'Observação Cliente',
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 30,
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
              )
            : BaseCard(
                borderColor: Theme.of(context).colorScheme.error,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        const Gap(8),
                        SelectableText(
                          'Informação',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    const Gap(14),
                    Row(
                      children: [
                        Flexible(
                          child: SelectableText(
                            'Cliente ${walletCubit.order?.orderHeader.customer?.name} está com inadimplência em seu cadastro, verifique antes de confirmar.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              )
        : const SizedBox.shrink();
  }
}

class CustomerDebitInfoAlertDialog extends StatefulWidget {
  final String customerName;
  final String customerId;
  final Function(bool? confirm) onConfirmDialog;

  const CustomerDebitInfoAlertDialog({
    super.key,
    required this.onConfirmDialog,
    required this.customerName,
    required this.customerId,
  });

  @override
  State<CustomerDebitInfoAlertDialog> createState() =>
      _CustomerDebitInfoAlertDialogState();

  static Future<void> show({
    required BuildContext context,
    required Function(bool? confirm) onConfirmDialog,
    required final String customerName,
    required final String customerId,
  }) {
    return showDialog(
      context: context,
      builder: (context) => CustomerDebitInfoAlertDialog(
        onConfirmDialog: onConfirmDialog,
        customerName: customerName,
        customerId: customerId,
      ),
    );
  }
}

class _CustomerDebitInfoAlertDialogState
    extends State<CustomerDebitInfoAlertDialog> {
  late final OrderWalletCubit walletCubit;
  CustomerDebitFinance? _customerDebitFinance;

  @override
  void initState() {
    walletCubit = getIt<OrderWalletCubit>();
    super.initState();
  }

  @override
  void didChangeDependencies() async {
    final customerDebit =
        await walletCubit.searchCustomerHasDebit(customerId: widget.customerId);

    setState(() {
      _customerDebitFinance = customerDebit;
    });

    super.didChangeDependencies();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_customerDebitFinance != null &&
        !_customerDebitFinance!.hasDebitFinance) {
      widget.onConfirmDialog(true);
      Navigator.of(context).pop();
    }

    return _customerDebitFinance != null &&
            _customerDebitFinance!.hasDebitFinance &&
            !(getIt<MenuCubit>().user?.profile?.isB2B ?? false)
        ? SizedBox(
            width: 300,
            child: AlertDialog(
              title: Text(
                'Atenção!',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SelectableText(
                    'Cliente ${widget.customerName} está com inadimplência em seu cadastro, verifique antes de confirmar.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              contentPadding: const EdgeInsets.only(
                left: 24,
                right: 24,
                bottom: 8,
                top: 8,
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    widget.onConfirmDialog(false);
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    'Cancelar',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    widget.onConfirmDialog(true);
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    'Continuar',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          )
        : _customerDebitFinance == null
            ? const AlertDialog(
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BaseCircularLoadingIndicator(),
                  ],
                ),
                contentPadding: EdgeInsets.only(
                  left: 24,
                  right: 24,
                  bottom: 8,
                  top: 8,
                ),
              )
            : const SizedBox.shrink();
  }
}
