import 'package:app_jspecas/modules/vehicle/data/models/product_vehicle_application_model.dart';
import 'package:flutter/material.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:jslabs_theme/widgets/primitives/base_card.dart';
import 'package:gap/gap.dart';
import 'package:jslabs_theme/widgets/primitives/base_text_form_field.dart';

class ApplicationTable extends StatefulWidget {
  final List<ProductVehicleApplicationModel> productApplications;

  const ApplicationTable({
    super.key,
    required this.productApplications,
  });

  @override
  State<ApplicationTable> createState() => _ApplicationTableState();
}

class _ApplicationTableState extends State<ApplicationTable> {
  late _RowsDataSourceTable _rowsDataSourceTable;
  final TextEditingController _searchController = TextEditingController();
  int _columnIndex = 0;
  bool _ascending = true;

  @override
  void initState() {
    super.initState();
    _rowsDataSourceTable =
        _RowsDataSourceTable(context, widget.productApplications);
  }

  void _filterData(String query) {
    setState(() {
      _rowsDataSourceTable.filter(query);
    });
  }

  void _sort(
    String Function(ProductVehicleApplicationModel application) getField,
    int columnIndex,
    bool ascending,
  ) {
    setState(() {
      _columnIndex = columnIndex;
      _ascending = ascending;

      _rowsDataSourceTable.sort(getField, columnIndex, ascending);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              flex: 2,
              child: SelectableText(
                'Aplicações',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            if (!MaterialTheme.isCompactScreen(context))
              Flexible(
                flex: 1,
                child: BaseTextFormField(
                  controller: _searchController,
                  decoration: BaseTextFormFieldDecorationType.outlined,
                  suffixWidget: const Icon(
                    Icons.search_rounded,
                    size: 20,
                  ),
                  hintText: 'Pesquise por uma aplicação',
                  maxLines: 1,
                  textInputAction: TextInputAction.next,
                  onChanged: (value) => _filterData(value),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 14,
                      ),
                  hintStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 14,
                        color: Theme.of(context).colorScheme.secondaryContainer,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              )
          ],
        ),
        if (MaterialTheme.isCompactScreen(context))
          Column(
            children: [
              const Gap(8),
              BaseTextFormField(
                controller: _searchController,
                decoration: BaseTextFormFieldDecorationType.outlined,
                suffixWidget: const Icon(
                  Icons.search_rounded,
                  size: 20,
                ),
                hintText: 'Pesquise por uma aplicação',
                maxLines: 1,
                textInputAction: TextInputAction.next,
                onChanged: (value) => _filterData(value),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 14,
                    ),
                hintStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 14,
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ),
        const Gap(16),
        BaseCard(
          child: Theme(
            data: Theme.of(context).copyWith(
              cardTheme: CardThemeData(
                elevation: 0,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
              hoverColor: Theme.of(context)
                  .colorScheme
                  .secondaryContainer
                  .withOpacity(0.1),
              iconTheme: IconThemeData(
                color: Theme.of(context).colorScheme.primary,
              ),
              dataTableTheme: DataTableThemeData(
                dataRowColor: WidgetStateProperty.all(
                  Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ),
            child: Localizations.override(
              context: context,
              locale: const Locale('pt', 'BR'),
              child: PaginatedDataTable(
                columns: <DataColumn>[
                  DataColumn(
                    onSort: (columnIndex, ascending) => _sort(
                      (application) => application.brand,
                      columnIndex,
                      ascending,
                    ),
                    label: Text(
                      'Montadora',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 20,
                          ),
                    ),
                  ),
                  DataColumn(
                    onSort: (columnIndex, ascending) => _sort(
                      (application) => application.name,
                      columnIndex,
                      ascending,
                    ),
                    label: Text(
                      'Veículo',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 20,
                          ),
                    ),
                  ),
                  DataColumn(
                    onSort: (columnIndex, ascending) => _sort(
                      (application) => application.model,
                      columnIndex,
                      ascending,
                    ),
                    label: Text(
                      'Modelo',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 20,
                          ),
                    ),
                  ),
                  DataColumn(
                    onSort: (columnIndex, ascending) => _sort(
                      (application) => application.engine,
                      columnIndex,
                      ascending,
                    ),
                    label: Text(
                      'Motor',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 20,
                          ),
                    ),
                  ),
                  DataColumn(
                    onSort: (columnIndex, ascending) => _sort(
                      (application) => application.configuration,
                      columnIndex,
                      ascending,
                    ),
                    label: Text(
                      'Config. Motor',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 20,
                          ),
                    ),
                  ),
                  DataColumn(
                    onSort: (columnIndex, ascending) => _sort(
                      (application) => application.startYear.toString(),
                      columnIndex,
                      ascending,
                    ),
                    label: Text(
                      'Início',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 20,
                          ),
                    ),
                  ),
                  DataColumn(
                    onSort: (columnIndex, ascending) => _sort(
                      (application) => application.endYear.toString(),
                      columnIndex,
                      ascending,
                    ),
                    label: Text(
                      'Fim',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 20,
                          ),
                    ),
                  ),
                ],
                source: _rowsDataSourceTable,
                rowsPerPage: 5,
                arrowHeadColor: Theme.of(context).colorScheme.primary,
                sortAscending: _ascending,
                sortColumnIndex: _columnIndex,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RowsDataSourceTable extends DataTableSource {
  final BuildContext buildContext;
  final List<ProductVehicleApplicationModel> productApplications;

  _RowsDataSourceTable(
    this.buildContext,
    this.productApplications,
  ) {
    _filteredApplications = productApplications;
  }

  List<ProductVehicleApplicationModel> _filteredApplications = [];

  void filter(String query) {
    if (query.isEmpty) {
      _filteredApplications = productApplications;
    } else {
      _filteredApplications = productApplications
          .where(
            (application) =>
                application.name.toLowerCase().contains(
                      query.toLowerCase(),
                    ) ||
                application.brand.toLowerCase().contains(
                      query.toLowerCase(),
                    ) ||
                application.model.toLowerCase().contains(
                      query.toLowerCase(),
                    ) ||
                application.engine.toLowerCase().contains(
                      query.toLowerCase(),
                    ) ||
                application.configuration.toLowerCase().contains(
                      query.toLowerCase(),
                    ) ||
                application.startYear.toString().toLowerCase().contains(
                      query.toLowerCase(),
                    ) ||
                application.endYear.toString().toLowerCase().contains(
                      query.toLowerCase(),
                    ),
          )
          .toList();
    }
    notifyListeners();
  }

  void sort(
    String Function(ProductVehicleApplicationModel application) getField,
    int columnIndex,
    bool ascending,
  ) {
    _filteredApplications.sort(
      (a, b) {
        final aValue = getField(a);
        final bValue = getField(b);

        return ascending
            ? aValue.toLowerCase().compareTo(bValue.toLowerCase())
            : bValue.toLowerCase().compareTo(aValue.toLowerCase());
      },
    );

    notifyListeners();
  }

  @override
  DataRow getRow(int index) {
    if (index >= _filteredApplications.length) return const DataRow(cells: []);
    final application = _filteredApplications[index];
    return DataRow(
      cells: [
        DataCell(
          SelectableText(
            application.brand,
            style: Theme.of(buildContext).textTheme.bodyMedium,
          ),
        ),
        DataCell(
          SelectableText(
            application.name,
            style: Theme.of(buildContext).textTheme.bodyMedium,
          ),
        ),
        DataCell(
          SelectableText(
            application.model,
            style: Theme.of(buildContext).textTheme.bodyMedium,
          ),
        ),
        DataCell(
          SelectableText(
            application.engine,
            style: Theme.of(buildContext).textTheme.bodyMedium,
          ),
        ),
        DataCell(
          SelectableText(
            application.configuration,
            style: Theme.of(buildContext).textTheme.bodyMedium,
          ),
        ),
        DataCell(
          SelectableText(
            application.startYear.toString(),
            style: Theme.of(buildContext).textTheme.bodyMedium,
          ),
        ),
        DataCell(
          SelectableText(
            application.endYear.toString(),
            style: Theme.of(buildContext).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }

  @override
  int get rowCount => _filteredApplications.length;

  @override
  bool get isRowCountApproximate => false;

  @override
  int get selectedRowCount => 0;
}
