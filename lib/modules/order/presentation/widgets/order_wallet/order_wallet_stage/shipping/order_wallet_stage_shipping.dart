// Flutter imports:

import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_debit_info_widget.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_shipping/order_shipping_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_shipping/order_shipping_state.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order/order_request_for_help.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/shipping/card_shipping.dart';
import 'package:brasil_fields/brasil_fields.dart';
import 'package:flash/flash_helper.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:currency_text_input_formatter/currency_text_input_formatter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';
import 'package:jslabs_theme/widgets/primitives/base_button.dart';
import 'package:jslabs_theme/widgets/primitives/base_card.dart';
// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_dropdown_button_form_field.dart';
import 'package:jslabs_theme/widgets/primitives/base_form_field.dart';
import 'package:jslabs_theme/widgets/primitives/base_overlay.dart';
import 'package:jslabs_theme/widgets/primitives/base_overlay_v2.dart';
import 'package:jslabs_theme/widgets/primitives/base_shimmer.dart';
import 'package:jslabs_theme/widgets/primitives/base_text_form_field.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:jslabs_theme/widgets/responsive/responsive_flexible.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/core/utils/validators.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/shipping/shipping_company_search.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_option.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_type.dart';

class OrderWalletStageShipping extends StatefulWidget {
  const OrderWalletStageShipping({super.key});

  @override
  State<OrderWalletStageShipping> createState() =>
      _OrderWalletStageShippingState();
}

class _OrderWalletStageShippingState extends State<OrderWalletStageShipping> {
  late final OrderShippingCubit shippingCubit;
  @override
  void initState() {
    shippingCubit = context.read<OrderShippingCubit>();

    super.initState();
  }

  @override
  void didChangeDependencies() async {
    if (shippingCubit.pickupStoreSelected == TypeShipping.delivery) {
      await shippingCubit.generateSimulateShipping();
    }

    if (shippingCubit.pickupStoreSelected == TypeShipping.pickupStore) {
      await shippingCubit.searchAddressStockCompany();
    }

    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderWalletCubit>();
    final cubitShipping = context.read<OrderShippingCubit>();

    return Padding(
      padding: const EdgeInsets.only(bottom: 100),
      child: BlocBuilder<OrderWalletCubit, OrderWalletState>(
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if ((state is! OrderWalletLoading) &&
                  MaterialTheme.isCompactScreen(context))
                const CustomerDebitInfoWidget(),
              SizedBox(
                width: double.infinity,
                child: SelectableText(
                  'Transporte',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              const Gap(16),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Flexible(
                    flex: MaterialTheme.isCompactScreen(context) ? 1 : 0,
                    child: CardTypeShipping(
                      isSelected: cubitShipping.pickupStoreSelected ==
                          TypeShipping.pickupStore,
                      onTap: () async {
                        if (cubitShipping.pickupStoreSelected ==
                            TypeShipping.pickupStore) {
                          return;
                        }
                        await showDialog(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: const Text('Alerta'),
                              content: const Text(
                                'Deseja selecionar o frete como Retirar em loja para o pedido?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    GoRouter.of(context).pop();
                                  },
                                  child: const Text('Não'),
                                ),
                                TextButton(
                                  onPressed: () async {
                                    GoRouter.of(context).pop();
                                    await cubitShipping.setToPickUp();
                                  },
                                  child: const Text('Sim'),
                                ),
                              ],
                            );
                          },
                        );
                      },
                      titlePayment: 'Retirada',
                      typeShipping: TypeShipping.pickupStore,
                    ),
                  ),
                  const Gap(8),
                  Flexible(
                    flex: MaterialTheme.isCompactScreen(context) ? 1 : 0,
                    child: CardTypeShipping(
                      isSelected: cubitShipping.pickupStoreSelected ==
                          TypeShipping.delivery,
                      onTap: () async {
                        await cubitShipping.setToDelivery();
                      },
                      titlePayment:
                          getIt<MenuCubit>().user?.profile?.isB2B ?? false
                              ? 'Entrega'
                              : 'Transportadora',
                      typeShipping: TypeShipping.delivery,
                    ),
                  ),
                ],
              ),
              const Gap(6),
              const Divider(),
              const Gap(6),
              AnimatedSize(
                curve: Curves.easeInOut,
                duration: const Duration(milliseconds: 300),
                child: SizedBox(
                  height:
                      cubitShipping.pickupStoreSelected == TypeShipping.delivery
                          ? cubitShipping.listSimulatedShipping.isEmpty
                              ? MaterialTheme.isCompactScreen(context)
                                  ? 400
                                  : 180
                              : 140
                          : 0,
                  child: const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: SimulateShippingList(),
                  ),
                ),
              ),
              if ((getIt<MenuCubit>().user?.profile?.isB2B ?? false) &&
                  cubitShipping.pickupStoreSelected == TypeShipping.pickupStore)
                _pickupPreviewB2b(context),
              if (!(getIt<MenuCubit>().user?.profile?.isB2B ?? false))
                Form(
                  key: cubit.shippingFormKey,
                  child: Column(
                    children: [
                      Flex(
                        direction: MaterialTheme.getScreenSize(context) ==
                                ScreenSize.compact
                            ? Axis.vertical
                            : Axis.horizontal,
                        children: [
                          ResponsiveFlexible(
                            child: BaseOverlay(
                              overlayChild: const ShippingCompanySearch(),
                              child: BaseFormField(
                                labelText: 'Transportadora',
                                hintText: 'Selecione a transportadora',
                                validator: (value) {
                                  if (cubit.order?.orderHeader.orderShipping
                                          ?.shippingCompany ==
                                      null) {
                                    return 'Informe a transportadora';
                                  }
                                  return null;
                                },
                                initialValue: cubit
                                            .order
                                            ?.orderHeader
                                            .orderShipping
                                            ?.shippingCompany
                                            ?.corporateName !=
                                        null
                                    ? '${cubit.order?.orderHeader.orderShipping?.shippingCompany?.id} - ${cubit.order?.orderHeader.orderShipping?.shippingCompany?.corporateName}'
                                    : null,
                                subTitle: cubit.order?.orderHeader.orderShipping
                                            ?.shippingCompany?.document !=
                                        null
                                    ? Helpers.maskDocument(cubit
                                        .order
                                        ?.orderHeader
                                        .orderShipping
                                        ?.shippingCompany
                                        ?.document)
                                    : null,
                                suffixIcon: Icons.edit,
                                onTap: () async {
                                  if (MaterialTheme.getScreenSize(context) !=
                                      ScreenSize.compact) {
                                    return;
                                  }
                                  await showModalBottomSheet(
                                    context: context,
                                    showDragHandle: true,
                                    isScrollControlled: true,
                                    builder: (context) {
                                      return const ShippingCompanySearch();
                                    },
                                  );
                                },
                              ),
                            ),
                          ),
                          const Gap(16),
                          ResponsiveFlexible(
                            child: BaseDropdownButtonFormField<ShippingOption>(
                              labelText: 'CIF / FOB',
                              filled: true,
                              hintText: 'Selecione a modalidade',
                              validator: (value) {
                                if (cubit.order?.orderHeader.orderShipping
                                        ?.shippingOption ==
                                    null) {
                                  return 'Informe a se a modalidade é CIF ou FOB';
                                }
                                return null;
                              },
                              value: cubit.order?.orderHeader.orderShipping
                                  ?.shippingOption,
                              items: cubit.shippingOptions.map((e) {
                                return DropdownMenuItem(
                                  value: e,
                                  child: Text(e.name ?? ''),
                                );
                              }).toList(),
                              onChanged: (value) async {
                                await cubit.selectShippingOption(
                                    shippingOption: value!);
                              },
                            ),
                          ),
                        ],
                      ),
                      const Gap(16),
                      Flex(
                        direction: MaterialTheme.getScreenSize(context) ==
                                ScreenSize.compact
                            ? Axis.vertical
                            : Axis.horizontal,
                        children: [
                          ResponsiveFlexible(
                            child: BaseDropdownButtonFormField<ShippingType>(
                              labelText: 'Tipo de frete',
                              hintText: 'Selecione o tipo de frete',
                              filled: true,
                              validator: (value) {
                                if (cubit.order?.orderHeader.orderShipping
                                        ?.shippingType ==
                                    null) {
                                  return 'Informe o tipo de frete';
                                }
                                return null;
                              },
                              value: cubit.order?.orderHeader.orderShipping
                                  ?.shippingType,
                              items: cubit.shippingTypes.map((e) {
                                return DropdownMenuItem(
                                  value: e,
                                  child: Text(e.name!),
                                );
                              }).toList(),
                              onChanged: (value) async {
                                await cubit.selectShippingType(
                                    shippingType: value!);
                              },
                            ),
                          ),
                          const Gap(16),
                          ResponsiveFlexible(
                            child: BaseOverlayV2(
                                overlayChildren: [
                                  BaseModalBottomSheet(
                                    topPadding: true,
                                    icon: Icons.local_shipping_outlined,
                                    title: 'Valor do frete',
                                    child: Column(
                                      children: [
                                        BaseTextFormField(
                                          hintText: 'Informe o valor do frete',
                                          decoration:
                                              BaseTextFormFieldDecorationType
                                                  .outlined,
                                          textHeight: 2.0,
                                          controller:
                                              cubit.shippingPriceController,
                                          inputFormatters: [
                                            CurrencyTextInputFormatter(
                                              locale: 'pt_BR',
                                              symbol: 'R\$',
                                            ),
                                          ],
                                          validator: (value) =>
                                              Validators.empty(value),
                                          onFieldSubmitted: (value) async {
                                            await cubit.setShippingPrice(
                                              shippingPrice: double.parse(
                                                value
                                                    .replaceAll('R\$', '')
                                                    .replaceAll('.', '')
                                                    .replaceAll(',', '.'),
                                              ),
                                            );
                                          },
                                        ),
                                        const Gap(8),
                                        BaseButton(
                                          onPressed: () {
                                            cubit.setShippingPrice(
                                              shippingPrice: double.parse(
                                                cubit.shippingPriceController
                                                    .text
                                                    .replaceAll('R\$', '')
                                                    .replaceAll('.', '')
                                                    .replaceAll(',', '.'),
                                              ),
                                            );
                                          },
                                          child: Text(
                                            'Confirmar',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onPrimary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ],
                                builder: (context, controller, overlay) {
                                  return BaseFormField(
                                    labelText: 'Valor do frete',
                                    hintText: 'Informe o valor do frete',
                                    textHeight: 3.0,
                                    initialValue: cubit.order?.orderHeader
                                                .orderShipping?.price !=
                                            null
                                        ? UtilBrasilFields.obterReal(
                                            cubit.order!.orderHeader
                                                .orderShipping!.price!
                                                .toDouble(),
                                            moeda: true,
                                          )
                                        : null,
                                    validator: (value) =>
                                        Validators.empty(value),
                                    onTap: () {
                                      if (MaterialTheme.isCompactScreen(
                                          context)) {
                                        showModalBottomSheet(
                                          context: context,
                                          isScrollControlled: true,
                                          showDragHandle: true,
                                          builder: (context) {
                                            return BaseModalBottomSheet(
                                              icon:
                                                  Icons.local_shipping_outlined,
                                              title: 'Valor do frete',
                                              child: Column(
                                                children: [
                                                  BaseTextFormField(
                                                    hintText:
                                                        'Informe o valor do frete',
                                                    decoration:
                                                        BaseTextFormFieldDecorationType
                                                            .outlined,
                                                    textHeight: 2.0,
                                                    controller: cubit
                                                        .shippingPriceController,
                                                    inputFormatters: [
                                                      CurrencyTextInputFormatter(
                                                        locale: 'pt_BR',
                                                        symbol: 'R\$',
                                                      ),
                                                    ],
                                                    validator: (value) =>
                                                        Validators.empty(value),
                                                    onFieldSubmitted:
                                                        (value) async {
                                                      await cubit
                                                          .setShippingPrice(
                                                        shippingPrice:
                                                            double.parse(
                                                          value
                                                              .replaceAll(
                                                                  'R\$', '')
                                                              .replaceAll(
                                                                  '.', '')
                                                              .replaceAll(
                                                                  ',', '.'),
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                  const Gap(8),
                                                  BaseButton(
                                                    onPressed: () {
                                                      cubit.setShippingPrice(
                                                        shippingPrice:
                                                            double.parse(
                                                          cubit
                                                              .shippingPriceController
                                                              .text
                                                              .replaceAll(
                                                                  'R\$', '')
                                                              .replaceAll(
                                                                  '.', '')
                                                              .replaceAll(
                                                                  ',', '.'),
                                                        ),
                                                      );
                                                      Navigator.of(context)
                                                          .pop();
                                                    },
                                                    child: Text(
                                                      'Confirmar',
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .bodyMedium
                                                          ?.copyWith(
                                                            color: Theme.of(
                                                                    context)
                                                                .colorScheme
                                                                .onPrimary,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                    ),
                                                  )
                                                ],
                                              ),
                                            );
                                          },
                                        );
                                      } else {
                                        if (controller.isOpen) {
                                          controller.close();
                                        } else {
                                          controller.open();
                                        }
                                      }
                                    },
                                  );
                                }),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
            ],
          );
        },
      ),
    );
  }

  Widget _pickupPreviewB2b(BuildContext context) {
    return BlocBuilder<OrderShippingCubit, OrderShippingState>(
      builder: (context, state) {
        final walletCubit = getIt<OrderWalletCubit>();
        if (state is OrderShippingLoading) {
          return BaseShimmer(
            height: 140,
            width: MaterialTheme.isCompactScreen(context) ? null : 260,
          );
        }

        if (state is OrderShippingLoaded && state.stockCompanyAddress == null) {
          return _pickupCheck();
        }

        if (state is OrderShippingLoaded && state.stockCompanyAddress != null) {
          return Column(
            children: [
              Text(
                'Endereço de filial de retirada',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const Gap(4),
              SelectionArea(
                child: BaseCard(
                  borderColor: Theme.of(context).colorScheme.primary,
                  width: MaterialTheme.isCompactScreen(context) ? null : 300,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.place_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const Gap(8),
                          Text(
                            walletCubit.order?.orderHeader.stockCompany
                                    ?.fantasyName ??
                                'Nome Indisponível',
                            maxLines: 2,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                            textAlign: TextAlign.left,
                          ),
                        ],
                      ),
                      const Gap(8),
                      Column(
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  '${state.stockCompanyAddress?.streetAddress.type ?? 'Rua'} ${state.stockCompanyAddress?.streetAddress.name}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                  textAlign: TextAlign.left,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  '${state.stockCompanyAddress?.neighborhood.name}, ${state.stockCompanyAddress?.city.name} - ${state.stockCompanyAddress?.federalUnit.initials}',
                                  maxLines: 2,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.left,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  'CEP ${state.stockCompanyAddress?.postalCode}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                  textAlign: TextAlign.left,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        } else {
          return _pickupCheck();
        }
      },
    );
  }

  Widget _pickupCheck() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle_outline_rounded,
              size: 120,
              color: Theme.of(context).colorScheme.primary,
            ),
            Text(
              'Pedido definido como retirada!',
              style: Theme.of(context).textTheme.bodyMedium,
            )
          ],
        ),
      ),
    );
  }
}

class SimulateShippingList extends StatelessWidget {
  const SimulateShippingList({super.key});

  @override
  Widget build(BuildContext context) {
    final isB2b = (getIt<MenuCubit>().user?.profile?.isB2B ?? false);

    return BlocConsumer<OrderShippingCubit, OrderShippingState>(
      bloc: context.read<OrderShippingCubit>(),
      listener: (context, state) {
        if (state is OrderShippingError) {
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
        if (state is OrderShippingLoading || state is OrderShippingInitial) {
          return SingleChildScrollView(
            scrollDirection: isB2b ? Axis.vertical : Axis.horizontal,
            child: isB2b
                ? Column(
                    children: [
                      _listShimmerShipping(context, isB2b),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      _listShimmerShipping(context, isB2b),
                    ],
                  ),
          );
        }

        if (state is OrderShippingLoaded &&
                state.listSimulatedShipping.isEmpty ||
            state is OrderShippingError) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Center(
                  child: SelectableText(
                    isB2b
                        ? 'Nenhuma opção de frete disponível para sua região. Entre em contato com um de nossos vendedores para verificar a disponibilidade!'
                        : 'Nenhum frete disponível para o endereço atual, verifique ou tente novamente mais tarde.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 20,
                        ),
                  ),
                ),
                const Gap(16),
                MaterialTheme.isCompactScreen(context)
                    ? Column(
                        children: [
                          _refreshButton(context),
                          if (isB2b) const Gap(12),
                          if (isB2b) _helpButton(context),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _refreshButton(context),
                          if (isB2b) const Gap(12),
                          if (isB2b) _helpButton(context),
                        ],
                      )
              ],
            ),
          );
        }
        if (state is OrderShippingLoaded &&
            state.listSimulatedShipping.isNotEmpty) {
          return SingleChildScrollView(
            scrollDirection: isB2b ? Axis.vertical : Axis.horizontal,
            child: isB2b
                ? Column(
                    children: [
                      _listShippingWidgets(context, state, isB2b),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      _listShippingWidgets(context, state, isB2b),
                    ],
                  ),
          );
        } else {
          return const SizedBox.shrink();
        }
      },
    );
  }

  Widget _helpButton(BuildContext context) {
    return BaseButton(
      expands: false,
      borderRadius: 14,
      onPressed: () async {
        final cubit = context.read<OrderWalletCubit>();
        OrderRequestForHelpWidget.callOnlyModalHelp(
          context,
          order: cubit.order,
        );
      },
      color: Theme.of(context).colorScheme.primary,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            'assets/images/whatsapp.svg',
            height: 25,
            width: 25,
            theme:
                SvgTheme(currentColor: Theme.of(context).colorScheme.onPrimary),
          ),
          const Gap(8),
          Text(
            'Entrar em Contato',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 20,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
          ),
        ],
      ),
    );
  }

  Widget _refreshButton(BuildContext context) {
    return BaseButton(
      expands: false,
      filled: false,
      borderRadius: 14,
      onPressed: () async =>
          await context.read<OrderShippingCubit>().generateSimulateShipping(),
      color: Theme.of(context).colorScheme.primary,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.refresh_outlined,
            color: Theme.of(context).colorScheme.primary,
          ),
          const Gap(8),
          Text(
            'Recarregar',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
        ],
      ),
    );
  }

  Widget _listShippingWidgets(
      BuildContext context, OrderShippingLoaded state, bool isB2b) {
    return MaterialTheme.isCompactScreen(context) ||
            (!isB2b && !MaterialTheme.isCompactScreen(context))
        ? SizedBox(
            height:
                isB2b && MaterialTheme.isCompactScreen(context) ? null : 130,
            child: ListView.separated(
              shrinkWrap: true,
              scrollDirection: isB2b && MaterialTheme.isCompactScreen(context)
                  ? Axis.vertical
                  : Axis.horizontal,
              separatorBuilder: (context, index) => const Gap(12),
              itemCount: state.listSimulatedShipping.length,
              itemBuilder: (context, index) => Padding(
                padding: EdgeInsets.only(bottom: index == 5 ? 80 : 0),
                child: isB2b && MaterialTheme.isCompactScreen(context)
                    ? Column(
                        children: [
                          _cardShipping(context, state, index),
                        ],
                      )
                    : Row(
                        children: [
                          _cardShipping(context, state, index),
                        ],
                      ),
              ),
            ),
          )
        : GridView.builder(
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 1,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 130,
            ),
            physics: const NeverScrollableScrollPhysics(),
            itemCount: state.listSimulatedShipping.length,
            itemBuilder: (context, index) =>
                _cardShipping(context, state, index),
          );
  }

  Widget _cardShipping(
      BuildContext context, OrderShippingLoaded state, int index) {
    return CardShipping(
      label:
          'Em até ${state.listSimulatedShipping[index].workingDays} dias úteis',
      titlePayment:
          state.listSimulatedShipping[index].companyShipping.corporateName ??
              'Não disponível',
      shippingValue: state.listSimulatedShipping[index].price.toDouble(),
      isSelected: context
          .read<OrderShippingCubit>()
          .isSelectShipping(state.listSimulatedShipping[index]),
      onTap: () async {
        await showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Alerta'),
              content: Text(
                'Deseja selecionar o frete da ${state.listSimulatedShipping[index].companyShipping.corporateName} para o pedido?',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    GoRouter.of(context).pop();
                  },
                  child: const Text('Não'),
                ),
                TextButton(
                  onPressed: () async {
                    GoRouter.of(context).pop();

                    await context
                        .read<OrderShippingCubit>()
                        .setSimulateSelected(
                          simulateShipping: state.listSimulatedShipping[index],
                        );
                  },
                  child: const Text('Sim'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _listShimmerShipping(BuildContext context, bool isB2b) {
    return MaterialTheme.isCompactScreen(context) ||
            (!isB2b && !MaterialTheme.isCompactScreen(context))
        ? SizedBox(
            height:
                isB2b && MaterialTheme.isCompactScreen(context) ? null : 130,
            child: ListView.separated(
              shrinkWrap: true,
              scrollDirection: isB2b && MaterialTheme.isCompactScreen(context)
                  ? Axis.vertical
                  : Axis.horizontal,
              separatorBuilder: (context, index) => const Gap(12),
              itemCount: 4,
              itemBuilder: (context, index) => Padding(
                padding: EdgeInsets.only(bottom: index == 5 ? 80 : 0),
                child: Row(
                  children: [
                    isB2b && MaterialTheme.isCompactScreen(context)
                        ? BaseShimmer(
                            width: MediaQuery.of(context).size.width * 0.89,
                            height: 130,
                          )
                        : BaseShimmer(
                            width:
                                isB2b && MaterialTheme.isCompactScreen(context)
                                    ? null
                                    : 280,
                            height:
                                isB2b && !MaterialTheme.isCompactScreen(context)
                                    ? 130
                                    : null,
                          ),
                  ],
                ),
              ),
            ),
          )
        : GridView.builder(
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 1,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 130,
            ),
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 4,
            itemBuilder: (context, index) => const BaseShimmer(),
          );
  }
}
