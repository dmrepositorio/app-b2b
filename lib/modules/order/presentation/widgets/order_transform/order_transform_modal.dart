import 'dart:developer';

import 'package:jslabs_theme/widgets/dialog/base_modal_dialog.dart';
import 'package:jslabs_theme/widgets/primitives/base_button.dart';
import 'package:jslabs_theme/widgets/primitives/base_circular_loading_indicator.dart';
import 'package:jslabs_theme/widgets/primitives/base_linear_loading_indicator.dart';
import 'package:jslabs_theme/widgets/primitives/base_shimmer.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_transform/order_transform_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_transform/order_transform_state.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_transform/order_transform_item_card.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_transform/order_transform_header.dart';
import 'package:flash/flash_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class OrderTransformModal extends StatefulWidget {
  final num orderId;
  final VoidCallback? onTransformed;
  final bool confirm;

  const OrderTransformModal({
    super.key,
    required this.orderId,
    required this.onTransformed,
    this.confirm = false,
  });

  @override
  State<OrderTransformModal> createState() => _OrderTransformModalState();

  static Future<void> show(
    BuildContext context, {
    required num orderId,
    VoidCallback? onTransformed,
    bool confirm = false,
  }) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useRootNavigator: true,
      builder: (context) {
        return OrderTransformModal(
          orderId: orderId,
          onTransformed: onTransformed,
          confirm: confirm,
        );
      },
    );
  }
}

class _OrderTransformModalState extends State<OrderTransformModal> {
  late final OrderTransformCubit _cubit;

  @override
  void initState() {
    _cubit = context.read<OrderTransformCubit>()
      ..loadOrder(
        orderId: widget.orderId.toInt(),
        showMainLoader: false,
      );

    super.initState();
  }

  bool _validateOrderItems(BuildContext context) {
    if (_cubit.order?.items.isEmpty ?? true) {
      context.showFlash<bool>(
        duration: const Duration(seconds: 10),
        builder: (context, controller) {
          return CustomBar(
            title: 'Erro',
            message: 'Não é possível transformar um orçamento vazio.',
            icon: Icons.warning_amber_rounded,
            controller: controller,
          );
        },
      );
      return false;
    }

    return true;
  }

  Future<void> _show(BuildContext context) async {
    if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
      await showDialog(
        context: context,
        builder: (context) {
          return BlocConsumer<OrderTransformCubit, OrderTransformState>(
              listener: (context, state) {
            if (state is OrderTransformError) {
              context.showFlash<bool>(
                duration: const Duration(seconds: 10),
                builder: (context, controller) {
                  return CustomBar(
                    title: 'Erro',
                    message: state.message,
                    icon: Icons.warning_amber_rounded,
                    controller: controller,
                  );
                },
              );
            }

            if (state is OrderTransformLoaded && state.transformedId != null) {
              context.showFlash<bool>(
                duration: const Duration(seconds: 10),
                builder: (context, controller) {
                  return CustomBar(
                    title: 'Aviso',
                    message:
                        'Pedido ${state.transformedId} criado com sucesso.',
                    icon: Icons.check_circle_outline_rounded,
                    controller: controller,
                    type: CustomBarType.success,
                  );
                },
              );
            }
          }, builder: (context, state) {
            return BaseModalDialog(
              icon: Icons.add_circle_outline_rounded,
              title: 'Selecionar Itens',
              subtitle: SelectableText(
                'Orçamento: ${widget.orderId}',
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.6),
                    ),
              ),
              closeButton: true,
              child: BaseLinearLoadingIndicatorWrapper(
                  isLoading: (state is OrderTransformLoading && state.force),
                  child: _partialItems(context, state)),
            );
          });
        },
      ).then(
        (value) {
          _cubit.clear();
        },
      );
      return;
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useRootNavigator: true,
      builder: (context) {
        return BlocBuilder<OrderTransformCubit, OrderTransformState>(
            builder: (context, state) {
          log('OrderTransformModal: $state');
          return BaseModalBottomSheet(
            icon: Icons.add_circle_outline_rounded,
            title: 'Selecionar Itens',
            subtitle: 'Orçamento: ${widget.orderId}',
            trailing: TextButton(
              onPressed: _cubit.itemsToTransform.isEmpty ||
                      (state is OrderTransformLoading && state.force)
                  ? null
                  : () async {
                      await _cubit.transformOrder(
                        order: _cubit.order!,
                        allowPartial: true,
                        confirm: widget.confirm,
                        onTransformed: widget.onTransformed,
                      );
                      if (!context.mounted) return;
                      context.pop();
                    },
              child: Text(
                'Selecionar',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: _cubit.itemsToTransform.isEmpty ||
                              (state is OrderTransformLoading && state.force)
                          ? Theme.of(context).colorScheme.secondaryContainer
                          : Theme.of(context).colorScheme.primary,
                    ),
              ),
            ),
            child: _partialItems(context, state),
          );
        });
      },
    ).then(
      (value) {
        _cubit.clear();
      },
    );
  }

  Widget _partialItems(BuildContext context, OrderTransformState state) {
    if (_cubit.order == null) {
      return const Text('Nenhum item selecionado.');
    }

    return ConstrainedBox(
      constraints: (state is OrderTransformLoading && state.force)
          ? const BoxConstraints()
          : BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.6,
            ),
      child: (state is OrderTransformLoading && state.force) &&
              MaterialTheme.isCompactScreen(context)
          ? const BaseCircularLoadingIndicator()
          : Column(
              children: [
                const OrderTransformHeader(),
                const Gap(16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Itens do Orçamento',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                const Gap(8),
                if (MaterialTheme.isCompactScreen(context))
                  Expanded(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: _cubit.orderItems.length,
                      itemBuilder: (context, index) {
                        final item = _cubit.orderItems[index];
                        return OrderTransformItemCard(
                          orderItem: item,
                          onSelected: (item, isQuantityChange) {
                            _cubit.updateItemsToTransform(
                              item,
                              isQuantityChange: isQuantityChange,
                            );
                          },
                        );
                      },
                      separatorBuilder: (context, index) {
                        return const Gap(16);
                      },
                    ),
                  )
                else
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: Helpers.getGridCrossAxisCount(
                          context,
                          minCount: 2,
                        ),
                        mainAxisExtent: 150,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                      ),
                      itemCount: _cubit.orderItems.length,
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        final item = _cubit.orderItems[index];
                        return OrderTransformItemCard(
                          orderItem: item,
                          onSelected: (item, isQuantityChange) {
                            _cubit.updateItemsToTransform(
                              item,
                              isQuantityChange: isQuantityChange,
                            );
                          },
                        );
                      },
                    ),
                  ),
                if (!MaterialTheme.isCompactScreen(context))
                  Align(
                    alignment: Alignment.centerRight,
                    child: BaseButton(
                      expands: false,
                      onPressed: _cubit.itemsToTransform.isEmpty ||
                              (state is OrderTransformLoading && state.force)
                          ? null
                          : () async {
                              await _cubit.transformOrder(
                                order: _cubit.order!,
                                allowPartial: true,
                                confirm: widget.confirm,
                                onTransformed: () {
                                  widget.onTransformed?.call();
                                  if (!context.mounted) return;
                                  context.pop();
                                },
                              );
                            },
                      child: Text('Selecionar',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onPrimary,
                                fontWeight: FontWeight.w600,
                              )),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _content(BuildContext context) {
    return Column(
      children: [
        ListTile(
          contentPadding:
              MaterialTheme.isCompactScreen(context) ? EdgeInsets.zero : null,
          leading: Icon(
            Icons.fact_check_outlined,
            color: Theme.of(context).colorScheme.primary,
          ),
          title: const Text('Todos os itens'),
          subtitle: Text(
            'Este orçamento e todos os seus produtos serão transformados em um novo pedido.',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                ),
          ),
          onTap: () async {
            if (!_validateOrderItems(context)) return;

            await _cubit.transformOrder(
              order: _cubit.order!,
              onTransformed: widget.onTransformed,
              confirm: widget.confirm,
            );
          },
        ),
        ListTile(
          contentPadding:
              MaterialTheme.isCompactScreen(context) ? EdgeInsets.zero : null,
          leading: Icon(
            Icons.check_circle_outline_rounded,
            color: Theme.of(context).colorScheme.primary,
          ),
          title: const Text('Apenas itens selecionados'),
          subtitle: Text(
            'Apenas os produtos selecionados serão transformados em um novo pedido.',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                ),
          ),
          onTap: () async {
            if (!_validateOrderItems(context)) return;

            await _show(context);
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OrderTransformCubit, OrderTransformState>(
      listener: (context, state) {
        if (state is OrderTransformError) {
          context.showFlash<bool>(
            duration: const Duration(seconds: 10),
            builder: (context, controller) {
              return CustomBar(
                title: 'Erro',
                message: state.message,
                icon: Icons.warning_amber_rounded,
                controller: controller,
              );
            },
          );
        }

        if (state is OrderTransformLoaded && state.transformedId != null) {
          context.showFlash<bool>(
            duration: const Duration(seconds: 10),
            builder: (context, controller) {
              return CustomBar(
                title: 'Aviso',
                message: 'Pedido ${state.transformedId} criado com sucesso.',
                icon: Icons.check_circle_outline_rounded,
                controller: controller,
                type: CustomBarType.success,
              );
            },
          );
        }
      },
      builder: (context, state) {
        if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
          return state is OrderTransformLoading
              ? const Column(
                  children: [
                    ListTileShimmer(),
                    Gap(16),
                    ListTileShimmer(),
                  ],
                )
              : _content(context);
        }

        return BaseModalBottomSheet(
          icon: Icons.note_add_outlined,
          title: 'Gerar Pedido',
          child: (state is OrderTransformLoading)
              ? const Column(
                  children: [
                    ListTileShimmer(),
                    Gap(16),
                    ListTileShimmer(),
                  ],
                )
              : _content(context),
        );
      },
    );
  }
}

class ListTileShimmer extends StatelessWidget {
  const ListTileShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const ListTile(
      leading: BaseShimmer(
        width: 30,
        height: 30,
      ),
      title: BaseShimmer(
        width: 200,
        height: 14,
      ),
      subtitle: BaseShimmer(
        width: 60,
        height: 12,
      ),
    );
  }
}
