// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_expandable_section.dart';
import 'package:jslabs_theme/widgets/primitives/base_form_field.dart';
import 'package:jslabs_theme/widgets/primitives/base_text_form_field.dart';
import 'package:jslabs_theme/widgets/responsive/responsive_flexible.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/order/domain/entities/order.dart';

class OrderGeneralInformationSection extends StatelessWidget {
  final Order? order;
  const OrderGeneralInformationSection({
    super.key,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    return BaseExpandableSection(
      title: 'Informações Gerais',
      initiallyExpanded: true,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: BaseFormField(
                  labelText: 'Número Único',
                  initialValue: order?.orderHeader.id.toString(),
                ),
              ),
              const Gap(16),
              Expanded(
                child: BaseFormField(
                  labelText: 'Número Nota',
                  initialValue: order?.orderHeader.orderNumber != null
                      ? order?.orderHeader.orderNumber.toString()
                      : 'Pendente',
                ),
              ),
            ],
          ),
          const Gap(16),
          Row(
            children: [
              Expanded(
                child: BaseFormField(
                  labelText: 'Tipo de Saída',
                  initialValue: order?.orderHeader.outputType?.value,
                ),
              ),
              const Gap(16),
              Expanded(
                child: BaseFormField(
                  labelText: 'Data de Negociação',
                  initialValue: Helpers.dateTimeToString(
                    order?.orderHeader.negotiationDate,
                  ),
                ),
              ),
            ],
          ),
          const Gap(16),
          Flex(
            direction:
                MaterialTheme.getScreenSize(context) == ScreenSize.compact
                    ? Axis.vertical
                    : Axis.horizontal,
            children: [
              if (order?.orderHeader.negotiation != null) ...[
                ResponsiveFlexible(
                  child: BaseFormField(
                    labelText: 'Tipo de Negociação',
                    initialValue:
                        '${order?.orderHeader.negotiation?.negotiationId} - ${order?.orderHeader.negotiation?.description}',
                    subTitle: order
                        ?.orderHeader.negotiation?.subNegotiationDescription,
                    prefixIcon: Helpers.mapNegotiationToIcon(
                      order!.orderHeader.negotiation!.negotiationId,
                    ),
                  ),
                ),
                const Gap(16),
              ],
              if (order?.orderHeader.operation != null) ...[
                ResponsiveFlexible(
                  child: BaseFormField(
                    labelText: 'TOP',
                    initialValue:
                        '${order?.orderHeader.operation?.id} - ${order?.orderHeader.operation?.description}',
                  ),
                ),
              ],
            ],
          ),
          const Gap(16),
          Flex(
            direction:
                MaterialTheme.getScreenSize(context) == ScreenSize.compact
                    ? Axis.vertical
                    : Axis.horizontal,
            children: [
              if (order?.orderHeader.company != null) ...[
                ResponsiveFlexible(
                  child: BaseFormField(
                    labelText: 'Empresa de Negociação',
                    initialValue:
                        '${order?.orderHeader.company?.id} - ${order?.orderHeader.company?.fantasyName}',
                  ),
                ),
                const Gap(16),
              ],
              if (order?.orderHeader.stockCompany != null) ...[
                ResponsiveFlexible(
                  child: BaseFormField(
                    labelText: 'Empresa de Estoque',
                    initialValue:
                        '${order?.orderHeader.stockCompany?.id} - ${order?.orderHeader.stockCompany?.fantasyName}',
                  ),
                ),
              ],
            ],
          ),
          const Gap(16),
          Row(
            children: [
              if (order?.orderHeader.resultCenter != null) ...[
                Expanded(
                  child: BaseFormField(
                    labelText: 'Centro de Resultado',
                    initialValue:
                        '${order?.orderHeader.resultCenter?.id} - ${order?.orderHeader.resultCenter?.description}',
                  ),
                ),
              ],
              if (order?.orderHeader.origin != null) ...[
                const Gap(16),
                Expanded(
                  child: BaseFormField(
                    labelText: 'Natureza',
                    initialValue:
                        '${order?.orderHeader.origin?.id} - ${order?.orderHeader.origin?.description}',
                  ),
                ),
              ],
            ],
          ),
          const Gap(16),
          Flex(
              direction:
                  MaterialTheme.getScreenSize(context) == ScreenSize.compact
                      ? Axis.vertical
                      : Axis.horizontal,
              children: [
                if (order?.orderHeader.internalObservation != null) ...[
                  ResponsiveFlexible(
                    child: BaseTextFormField(
                      labelText: 'Observação Interna',
                      minLines: 3,
                      maxLines: 5,
                      initialValue: order?.orderHeader.internalObservation,
                      decoration: BaseTextFormFieldDecorationType.outlined,
                      readOnly: true,
                    ),
                  ),
                  const Gap(16),
                ],
                if (order?.orderHeader.observation != null) ...[
                  ResponsiveFlexible(
                    child: BaseTextFormField(
                      labelText: 'Observação da Nota',
                      minLines: 3,
                      maxLines: 5,
                      initialValue: order?.orderHeader.observation,
                      decoration: BaseTextFormFieldDecorationType.outlined,
                      readOnly: true,
                    ),
                  ),
                ],
              ]),
          const Gap(16),
        ],
      ),
    );
  }
}
