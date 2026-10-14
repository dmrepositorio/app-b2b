// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:collection/collection.dart';
import 'package:gap/gap.dart';

// Project imports:
import 'package:app_jspecas/modules/product/domain/entities/part_number_history.dart';

class ProductDetailsDesktopPartNumberHistoryTable extends StatefulWidget {
  final List<PartNumberHistory> partNumberHistory;

  const ProductDetailsDesktopPartNumberHistoryTable({
    super.key,
    required this.partNumberHistory,
  });

  @override
  State<ProductDetailsDesktopPartNumberHistoryTable> createState() =>
      _ProductDetailsDesktopPartNumberHistoryTableState();
}

class _ProductDetailsDesktopPartNumberHistoryTableState
    extends State<ProductDetailsDesktopPartNumberHistoryTable> {
  bool _isExpanded = true;

  List<PartNumberHistory> get partNumberHistory {
    if (_isExpanded) {
      return widget.partNumberHistory;
    }
    return widget.partNumberHistory.length > 3
        ? widget.partNumberHistory.take(3).toList()
        : widget.partNumberHistory;
  }

  @override
  Widget build(BuildContext context) {
    final headerStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.bold,
        );
    final cellStyle = Theme.of(context).textTheme.bodySmall;
    const double cellPadding = 16;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(
          'Histórico Part Number',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const Gap(16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          child: Column(
            children: [
              Table(
                columnWidths: const {
                  0: FlexColumnWidth(1),
                  1: FlexColumnWidth(1),
                },
                children: [
                  TableRow(
                    children: [
                      TableCell(
                        child: SelectableText(
                          'Fabricante',
                          style: headerStyle,
                        ),
                      ),
                      TableCell(
                        child: SelectableText(
                          'Descrição',
                          style: headerStyle,
                        ),
                      ),
                    ],
                  ),
                  ...partNumberHistory.mapIndexed((index, partNumberHistory) {
                    return TableRow(
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: index == this.partNumberHistory.length - 1
                              ? BorderSide.none
                              : BorderSide(
                                  color: Theme.of(context).colorScheme.outline,
                                ),
                        ),
                      ),
                      children: [
                        TableCell(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: cellPadding),
                            child: SelectableText(
                              partNumberHistory.manufacturer,
                              style: cellStyle,
                            ),
                          ),
                        ),
                        TableCell(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: cellPadding),
                            child: SelectableText(
                              partNumberHistory.partNumber,
                              style: cellStyle,
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ],
              ),
              Align(
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: TextButton(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      switchInCurve: Curves.linear,
                      switchOutCurve: Curves.linear,
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: child,
                        );
                      },
                      child: Text(
                        key: ValueKey(_isExpanded),
                        _isExpanded ? 'Mostrar Menos' : 'Mostrar Mais',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                    onPressed: () {
                      setState(() {
                        _isExpanded = !_isExpanded;
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
