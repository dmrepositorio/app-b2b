import 'package:jslabs_theme/widgets/primitives/base_card.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_transform/order_transform_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_transform/order_transform_state.dart';
import 'package:brasil_fields/brasil_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class OrderTransformHeader extends StatelessWidget {
  const OrderTransformHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderTransformCubit>();
    return BlocBuilder<OrderTransformCubit, OrderTransformState>(
      builder: (context, state) {
        return BaseCard(
          child: SelectionArea(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: LabeledText(
                        label: 'Parceiro',
                        text: cubit.order?.orderHeader.customer?.name,
                      ),
                    ),
                    const Gap(16),
                    Expanded(
                      child: LabeledText(
                          label: 'Empresa',
                          text:
                              "${cubit.order?.orderHeader.stockCompany?.id} - ${cubit.order?.orderHeader.stockCompany?.shortName}"),
                    ),
                  ],
                ),
                const Gap(8),
                Divider(
                  color: Theme.of(context).colorScheme.outline,
                ),
                const Gap(8),
                Row(
                  children: [
                    Expanded(
                      child: LabeledText(
                        label: 'Total',
                        text: cubit.itemsTotal.toString(),
                        isPrice: true,
                      ),
                    ),
                    Expanded(
                      child: LabeledText(
                        label: 'Total Pendente',
                        text: cubit.pendingTotal.toString(),
                        isPrice: true,
                      ),
                    ),
                    Expanded(
                      child: LabeledText(
                        label: 'Total a Faturar',
                        text: cubit.totalToTransform.toString(),
                        isPrice: true,
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }
}

class LabeledText extends StatelessWidget {
  final String label;
  final String? text;
  final bool isPrice;
  final TextStyle? style;

  const LabeledText({
    super.key,
    required this.label,
    required this.text,
    this.isPrice = false,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        if (isPrice)
          Text(
            text == null
                ? 'R\$ 0,00'
                : UtilBrasilFields.obterReal(
                    double.parse(text!),
                    moeda: true,
                  ),
            style: style ??
                Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
          )
        else
          Text(
            text ?? 'Não informado',
            overflow: TextOverflow.ellipsis,
            style: style ??
                Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
          ),
      ],
    );
  }
}
