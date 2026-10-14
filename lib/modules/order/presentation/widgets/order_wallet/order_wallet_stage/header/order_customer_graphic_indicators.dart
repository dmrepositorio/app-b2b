import 'package:app_jspecas/modules/customer/data/models/customer_finances_graph_data_model.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer_finances_graph_data.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer_graph_indicator.dart';
import 'package:brasil_fields/brasil_fields.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:jslabs_theme/widgets/primitives/base_card.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class OrderCustomerGraphicIndicators extends StatelessWidget {
  final CustomerGraphIndicator customerGraphIndicatorModel;
  const OrderCustomerGraphicIndicators({
    super.key,
    required this.customerGraphIndicatorModel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SelectableText(
              'Financeiros',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
        const SizedBox(
          height: 8,
        ),
        BaseCard(
          child: Center(
            child: Column(
              children: [
                const Gap(16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: MaterialTheme.getScreenSize(context) !=
                            ScreenSize.compact
                        ? MediaQuery.sizeOf(context).width * 0.6
                        : null,
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Expanded(
                          flex: MaterialTheme.getScreenSize(context) ==
                                  ScreenSize.compact
                              ? 0
                              : 1,
                          child: SizedBox(
                            width: MaterialTheme.getScreenSize(context) ==
                                    ScreenSize.compact
                                ? getCustomerFinanceIndicator().length * 90
                                : null,
                            child: SfCartesianChart(
                              title: ChartTitle(
                                text: 'Pendentes',
                                textStyle: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontSize: 14),
                              ),
                              primaryYAxis: NumericAxis(
                                labelAlignment: LabelAlignment.end,
                                title: AxisTitle(
                                  text: 'Valores pendentes (R\$)',
                                  textStyle:
                                      Theme.of(context).textTheme.bodySmall,
                                ),
                                numberFormat: NumberFormat.currency(
                                  locale: 'pt_BR',
                                  symbol: '',
                                ),
                              ),
                              primaryXAxis: CategoryAxis(
                                arrangeByIndex: true,
                                title: AxisTitle(
                                  text: 'Vencimentos',
                                  textStyle:
                                      Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                              tooltipBehavior: TooltipBehavior(enable: true),
                              series: <CartesianSeries<
                                  CustomerFinancesGraphData, String>>[
                                ColumnSeries<CustomerFinancesGraphData, String>(
                                  name: '',
                                  dataSource: getCustomerFinanceIndicator(),
                                  pointColorMapper: (CustomerFinancesGraphData
                                              customerFinances,
                                          _) =>
                                      _getColorColumnGraph(
                                    CustomerFinancesType.fromName(
                                        customerFinances.type),
                                  ).$2,
                                  xValueMapper: (CustomerFinancesGraphData
                                              customerFinances,
                                          _) =>
                                      customerFinances.indicator.toString(),
                                  yValueMapper: (CustomerFinancesGraphData
                                              customerFinances,
                                          _) =>
                                      customerFinances.value,
                                  dataLabelSettings:
                                      const DataLabelSettings(isVisible: true),
                                  dataLabelMapper: (CustomerFinancesGraphData
                                              customerFinances,
                                          _) =>
                                      customerFinances.type,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(),
                if (customerGraphIndicatorModel.customerSummaryGraph != null)
                  Column(
                    children: [
                      Wrap(
                        alignment: MaterialTheme.getScreenSize(context) !=
                                ScreenSize.compact
                            ? WrapAlignment.center
                            : WrapAlignment.start,
                        crossAxisAlignment:
                            MaterialTheme.getScreenSize(context) !=
                                    ScreenSize.compact
                                ? WrapCrossAlignment.center
                                : WrapCrossAlignment.start,
                        children: [
                          Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize:
                                    MaterialTheme.isCompactScreen(context)
                                        ? MainAxisSize.max
                                        : MainAxisSize.min,
                                children: [
                                  SelectableText.rich(
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .secondary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                    TextSpan(
                                      text: 'Em atraso ',
                                      children: [
                                        TextSpan(
                                          text: UtilBrasilFields.obterReal(
                                              customerGraphIndicatorModel
                                                  .customerSummaryGraph!
                                                  .totalOverdue),
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                                color: _getColorColumnGraph(
                                                        CustomerFinancesType
                                                            .overdue)
                                                    .$2,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (MaterialTheme.isCompactScreen(context))
                                const SizedBox(
                                  width: 36,
                                  child: Divider(),
                                )
                            ],
                          ),
                          if (!MaterialTheme.isCompactScreen(context))
                            _verticalDivider(context),
                          Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize:
                                    MaterialTheme.isCompactScreen(context)
                                        ? MainAxisSize.max
                                        : MainAxisSize.min,
                                children: [
                                  SelectableText.rich(
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .secondary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                    TextSpan(
                                      text: 'A vencer ',
                                      children: [
                                        TextSpan(
                                          text: UtilBrasilFields.obterReal(
                                              customerGraphIndicatorModel
                                                  .customerSummaryGraph!
                                                  .totalDue),
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                                color: _getColorColumnGraph(
                                                        CustomerFinancesType
                                                            .toDay)
                                                    .$2,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (MaterialTheme.isCompactScreen(context))
                                const SizedBox(
                                  width: 36,
                                  child: Divider(),
                                )
                            ],
                          ),
                          if (!MaterialTheme.isCompactScreen(context))
                            _verticalDivider(context),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MaterialTheme.isCompactScreen(context)
                                ? MainAxisSize.max
                                : MainAxisSize.min,
                            children: [
                              SelectableText.rich(
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                TextSpan(
                                  text: 'Em aberto ',
                                  children: [
                                    TextSpan(
                                      text: UtilBrasilFields.obterReal(
                                          customerGraphIndicatorModel
                                              .customerSummaryGraph!
                                              .totalOverall),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: _getColorColumnGraph(
                                                    CustomerFinancesType.due)
                                                .$2,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Gap(22),
                      SizedBox(
                        width: MaterialTheme.getScreenSize(context) !=
                                ScreenSize.compact
                            ? MediaQuery.sizeOf(context).width * 0.5
                            : null,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SelectableText.rich(
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .secondary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                  TextSpan(
                                    text: 'Prazo médio receita: ',
                                    children: [
                                      TextSpan(
                                        text:
                                            '${customerGraphIndicatorModel.customerSummaryGraph!.averageTerm.round()} dias',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                SelectableText.rich(
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .secondary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                  TextSpan(
                                    text: 'Atraso médio receita: ',
                                    children: [
                                      TextSpan(
                                        text:
                                            '${customerGraphIndicatorModel.customerSummaryGraph!.averageDelay.round()} dias',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          ],
                        ),
                      )
                    ],
                  )
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _verticalDivider(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      height: 18,
      width: 2,
      color: Theme.of(context).dividerColor,
    );
  }

  List<CustomerFinancesGraphData> getCustomerFinanceIndicator() {
    return customerGraphIndicatorModel.customerFinancesGraphData ?? [];
  }

  (LinearGradient, Color) _getColorColumnGraph(CustomerFinancesType type) {
    switch (type) {
      case CustomerFinancesType.overdue:
        return (
          LinearGradient(
            colors: [
              Colors.redAccent.shade200,
              Colors.redAccent.shade400,
              Colors.redAccent.shade700,
            ],
            tileMode: TileMode.clamp,
          ),
          Colors.redAccent,
        );
      case CustomerFinancesType.toDay:
        return (
          LinearGradient(
            colors: [
              Colors.amberAccent.shade200,
              Colors.amberAccent.shade400,
              Colors.amberAccent.shade700,
            ],
            tileMode: TileMode.clamp,
          ),
          Colors.amberAccent,
        );

      case CustomerFinancesType.due:
        return (
          LinearGradient(
            colors: [
              Colors.blueAccent.shade200,
              Colors.blueAccent.shade400,
              Colors.blueAccent.shade700,
            ],
            tileMode: TileMode.clamp,
          ),
          Colors.blueAccent,
        );

      default:
        return (
          LinearGradient(
            colors: [
              Colors.grey.shade500,
              Colors.grey.shade600,
              Colors.grey.shade700,
            ],
            tileMode: TileMode.clamp,
          ),
          Colors.grey.shade700,
        );
    }
  }
}
