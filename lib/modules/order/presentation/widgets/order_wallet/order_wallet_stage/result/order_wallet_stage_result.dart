// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_debit_info_widget.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order/order_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order/order_request_for_help.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:jslabs_theme/widgets/primitives/base_card.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_error_refresh_display.dart';
import 'package:jslabs_theme/widgets/primitives/base_text_form_field.dart';
import 'package:jslabs_theme/widgets/responsive/responsive_flexible.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/clearance/presentation/widgets/clearance_card.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';

class OrderWalletStageResult extends StatelessWidget {
  const OrderWalletStageResult({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderWalletCubit>();

    return Padding(
      padding: const EdgeInsets.only(bottom: 100),
      child: BlocBuilder<OrderWalletCubit, OrderWalletState>(
        builder: (context, state) {
          if (state is OrderWalletError) {
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceDim,
              ),
              padding: const EdgeInsets.all(22),
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  BaseErrorRefreshDisplay(
                    message: 'Erro ao carregar resumo do pedido',
                    onConfirm: () async {
                      await cubit.loadOrderInfo();
                    },
                  ),
                ],
              ),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if ((state is! OrderWalletLoading) &&
                  MaterialTheme.isCompactScreen(context))
                const CustomerDebitInfoWidget(),
              SizedBox(
                width: double.infinity,
                child: SelectableText(
                  'Resumo',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              const Gap(16),
              Flex(
                crossAxisAlignment: CrossAxisAlignment.start,
                direction:
                    MaterialTheme.getScreenSize(context) == ScreenSize.compact
                        ? Axis.vertical
                        : Axis.horizontal,
                children: [
                  ResponsiveFlexible(
                    child: Focus(
                      onFocusChange: (hasFocus) =>
                          cubit.toggleEditing(shouldToggle: hasFocus),
                      child: BaseTextFormField(
                        labelText: 'Observação interna',
                        hintText: 'Digite uma observação interna',
                        decoration: BaseTextFormFieldDecorationType.outlined,
                        maxLength: 100,
                        minLines: MaterialTheme.getScreenSize(context) ==
                                ScreenSize.compact
                            ? 3
                            : 5,
                        maxLines: MaterialTheme.getScreenSize(context) ==
                                ScreenSize.compact
                            ? 5
                            : 10,
                        controller: cubit.internalObservationController,
                        onFieldSubmitted: (value) async {
                          await cubit.setInternalObservation(
                            internalObservation: value,
                          );
                        },
                        onChanged: (value) {
                          if (cubit.internalObservationDebounce?.isActive ??
                              false) {
                            cubit.internalObservationDebounce!.cancel();
                          }

                          cubit.internalObservationDebounce = Timer(
                            const Duration(seconds: 1),
                            () async {
                              await cubit.setInternalObservation(
                                internalObservation: value,
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                  const Gap(16),
                  ResponsiveFlexible(
                    child: Focus(
                      onFocusChange: (hasFocus) =>
                          cubit.toggleEditing(shouldToggle: hasFocus),
                      child: BaseTextFormField(
                        labelText: 'Observação da nota',
                        hintText: 'Digite uma observação da nota',
                        decoration: BaseTextFormFieldDecorationType.outlined,
                        minLines: MaterialTheme.getScreenSize(context) ==
                                ScreenSize.compact
                            ? 3
                            : 5,
                        maxLines: MaterialTheme.getScreenSize(context) ==
                                ScreenSize.compact
                            ? 5
                            : 10,
                        maxLength: 100,
                        controller: cubit.observationController,
                        onFieldSubmitted: (value) async {
                          await cubit.setObservation(
                            observation: value,
                          );
                        },
                        onChanged: (value) {
                          if (cubit.observationDebounce?.isActive ?? false) {
                            cubit.observationDebounce!.cancel();
                          }

                          cubit.observationDebounce = Timer(
                            const Duration(seconds: 1),
                            () async {
                              await cubit.setObservation(
                                observation: value,
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
              if (cubit.hasClearances) ...[
                const Gap(16),
                SizedBox(
                  width: double.infinity,
                  child: SelectableText(
                    'Liberações',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 20,
                        ),
                  ),
                ),
                const Gap(16),
                (getIt<MenuCubit>().user?.profile?.isB2B ?? false)
                    ? MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () {
                            OrderRequestForHelpWidget.callOnlyModalHelp(
                              context,
                              order: context.read<OrderCubit>().order,
                            );
                          },
                          child: Container(
                            width: MaterialTheme.isCompactScreen(context)
                                ? double.infinity
                                : 350,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border(
                                right: BorderSide(
                                  color: Theme.of(context).colorScheme.primary,
                                  width: 3,
                                ),
                              ),
                            ),
                            child: BaseCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: RichText(
                                          text: TextSpan(
                                            children: [
                                              TextSpan(
                                                text:
                                                    'Seu pedido possui liberações pendentes. Entre em contato com seu vendedor ou ',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium,
                                              ),
                                              TextSpan(
                                                text:
                                                    'clique aqui para solicitar ajuda!',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const Gap(6),
                                      SvgPicture.asset(
                                        'assets/images/whatsapp.svg',
                                        theme: SvgTheme(
                                          currentColor: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        ),
                                        height: 35,
                                        width: 35,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      )
                    : SizedBox(
                        height: 200,
                        width: double.infinity,
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: cubit.clearances.length,
                          physics: const NeverScrollableScrollPhysics(),
                          scrollDirection:
                              MaterialTheme.getScreenSize(context) ==
                                      ScreenSize.compact
                                  ? Axis.vertical
                                  : Axis.horizontal,
                          itemBuilder: (context, index) {
                            return ConstrainedBox(
                              constraints:
                                  MaterialTheme.getScreenSize(context) ==
                                          ScreenSize.compact
                                      ? const BoxConstraints()
                                      : const BoxConstraints(maxWidth: 400),
                              child: ClearanceCard(
                                clearance: cubit.clearances[index],
                              ),
                            );
                          },
                          separatorBuilder: (context, index) => const Gap(8),
                        ),
                      ),
              ]
              // ListView.separated(
              //   shrinkWrap: true,
              //   padding: const EdgeInsets.all(0),
              //   itemCount: cubit.filteredItems.length,
              //   physics: const NeverScrollableScrollPhysics(),
              //   itemBuilder: (context, index) {
              //     final item = cubit.filteredItems[index].keys.first;
              //     return
              //   },
              //   separatorBuilder: (context, index) => const Gap(0),
              // ),
            ],
          );
        },
      ),
    );
  }
}
