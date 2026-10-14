// Flutter imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:collection/collection.dart';
import 'package:gap/gap.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_list_tile_text_info.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_company_storage.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_storage_availability.dart';

// ignore: must_be_immutable
class ProductDetailsDesktopStockAvailabilityTable extends StatefulWidget {
  final ProductStorageAvailability storageAvailability;

  const ProductDetailsDesktopStockAvailabilityTable({
    super.key,
    required this.storageAvailability,
  });

  @override
  State<ProductDetailsDesktopStockAvailabilityTable> createState() =>
      _ProductDetailsDesktopStockAvailabilityTableState();
}

class _ProductDetailsDesktopStockAvailabilityTableState
    extends State<ProductDetailsDesktopStockAvailabilityTable> {
  bool _isExpanded = true;

  List<ProductCompanyStorage> get _companyStorages {
    if (_isExpanded) {
      return widget.storageAvailability.companyStorages;
    }

    return widget.storageAvailability.companyStorages.length > 3
        ? widget.storageAvailability.companyStorages.take(3).toList()
        : widget.storageAvailability.companyStorages;
    // return widget.storageAvailability.companyStorages.take(3).toList();
  }

  bool get isB2b => getIt<MenuCubit>().user?.profile?.isB2B ?? false;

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
          'Estoque do Produto',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        Row(
          children: [
            SelectableText.rich(
              TextSpan(
                text: 'Total Disponível: ',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                children: [
                  TextSpan(
                    text: widget.storageAvailability.totalAvailable.toString(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ),
            ),
            const Gap(22),
            SelectableText.rich(
              TextSpan(
                text: 'Total Reservado: ',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                children: [
                  TextSpan(
                    text: widget.storageAvailability.totalReserved.toString(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const Gap(22),
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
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
                columnWidths: {
                  0: const FlexColumnWidth(2),
                  1: const FlexColumnWidth(2),
                  if (!isB2b) 2: const FlexColumnWidth(2),
                  if (!isB2b) 3: const FlexColumnWidth(1),
                  4: const FlexColumnWidth(1),
                  if (!isB2b) 6: const FlexColumnWidth(1),
                },
                children: [
                  TableRow(
                    children: [
                      TableCell(
                        child: SelectableText(
                          'Empresa',
                          style: headerStyle,
                        ),
                      ),
                      if (!isB2b)
                        TableCell(
                          child: SelectableText(
                            'Código Local',
                            style: headerStyle,
                          ),
                        ),
                      if (!isB2b)
                        TableCell(
                          child: SelectableText(
                            'Nome Local',
                            style: headerStyle,
                          ),
                        ),
                      TableCell(
                        child: SelectableText(
                          'Disponível',
                          style: headerStyle,
                        ),
                      ),
                      TableCell(
                        child: SelectableText(
                          'Reservado',
                          style: headerStyle,
                        ),
                      ),
                      if (!isB2b)
                        const TableCell(
                          child: SizedBox.shrink(),
                        ),
                    ],
                  ),
                  ..._companyStorages.mapIndexed((index, storageAvailability) {
                    return TableRow(
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: index ==
                                  widget.storageAvailability.companyStorages
                                          .length -
                                      1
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
                              isB2b
                                  ? storageAvailability.shortCompanyName
                                  : '${storageAvailability.companyId} - ${storageAvailability.shortCompanyName}',
                              style: cellStyle,
                            ),
                          ),
                        ),
                        if (!isB2b)
                          TableCell(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: cellPadding),
                              child: SelectableText(
                                storageAvailability.locationId.toString(),
                                style: cellStyle,
                              ),
                            ),
                          ),
                        if (!isB2b)
                          TableCell(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: cellPadding),
                              child: SelectableText(
                                storageAvailability.locationDescription,
                                style: cellStyle,
                              ),
                            ),
                          ),
                        TableCell(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: cellPadding),
                            child: SelectableText(
                              storageAvailability.available.toString(),
                              style: cellStyle?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        TableCell(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: cellPadding),
                            child: SelectableText(
                              storageAvailability.reserved.toString(),
                              style: cellStyle?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        if (!isB2b)
                          TableCell(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: cellPadding,
                              ),
                              child: MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  onTap: () async {
                                    await showDialog(
                                      context: context,
                                      builder: (context) {
                                        return Dialog(
                                          child: SizedBox(
                                            width: MediaQuery.sizeOf(context)
                                                    .width *
                                                0.3,
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.all(22.0),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  SelectableText(
                                                    'Informações de Estoque',
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .headlineMedium,
                                                  ),
                                                  const Gap(22),
                                                  BaseListTileTextInfo(
                                                    field: 'Empresa',
                                                    value:
                                                        '${storageAvailability.companyId} - ${storageAvailability.shortCompanyName}',
                                                    horizontal: true,
                                                    dense: true,
                                                  ),
                                                  BaseListTileTextInfo(
                                                    field: 'Código Local',
                                                    value: storageAvailability
                                                        .locationId
                                                        .toString(),
                                                    horizontal: true,
                                                    dense: true,
                                                  ),
                                                  BaseListTileTextInfo(
                                                    field: 'Nome Local',
                                                    value: storageAvailability
                                                        .locationDescription,
                                                    horizontal: true,
                                                    dense: true,
                                                  ),
                                                  BaseListTileTextInfo(
                                                    field: 'Tipo',
                                                    value: storageAvailability
                                                        .type,
                                                    horizontal: true,
                                                    dense: true,
                                                  ),
                                                  BaseListTileTextInfo(
                                                    field: 'Autoridade',
                                                    value: storageAvailability
                                                        .authority,
                                                    horizontal: true,
                                                    dense: true,
                                                  ),
                                                  BaseListTileTextInfo(
                                                    field:
                                                        'Data de Atualização',
                                                    value: storageAvailability
                                                        .updatedAt
                                                        .toString(),
                                                    horizontal: true,
                                                    dense: true,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                  child: const Icon(
                                    Icons.info_outline_rounded,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  }).toList(),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: TextButton(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) {
                      return ScaleTransition(
                        scale: animation,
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
            ],
          ),
        ),
      ],
    );
  }
}
