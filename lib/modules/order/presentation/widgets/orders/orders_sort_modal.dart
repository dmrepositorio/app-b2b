import 'package:app_jspecas/modules/order/domain/entities/order_listing_sort.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/orders/orders_sort_option_item.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

enum SortOption {
  dateDesc,
  dateAsc,
  priceDesc,
  priceAsc,
  alphabeticAsc,
  alphabeticDesc,
}

extension SortOptionExtension on SortOption {
  IconData get icon {
    switch (this) {
      case SortOption.dateDesc:
        return Icons.date_range;
      case SortOption.dateAsc:
        return Icons.date_range;
      case SortOption.priceDesc:
        return Icons.attach_money;
      case SortOption.priceAsc:
        return Icons.attach_money;
      case SortOption.alphabeticAsc:
        return Icons.sort_by_alpha;
      case SortOption.alphabeticDesc:
        return Icons.sort_by_alpha;
    }
  }

  String get label {
    switch (this) {
      case SortOption.dateDesc:
        return 'Mais Recente';
      case SortOption.dateAsc:
        return 'Mais Antigo';
      case SortOption.priceDesc:
        return 'Maior Valor';
      case SortOption.priceAsc:
        return 'Menor Valor';
      case SortOption.alphabeticAsc:
        return 'A - Z Parceiro';
      case SortOption.alphabeticDesc:
        return 'Z - A Parceiro';
    }
  }

  String get value {
    switch (this) {
      case SortOption.dateDesc:
        return 'Data Neg.1';
      case SortOption.dateAsc:
        return 'Data Neg.2';
      case SortOption.priceDesc:
        return 'Valor1';
      case SortOption.priceAsc:
        return 'Valor2';
      case SortOption.alphabeticAsc:
        return 'parceiro1';
      case SortOption.alphabeticDesc:
        return 'parceiro2';
    }
  }

  SortType get sortType {
    switch (this) {
      case SortOption.dateDesc:
      case SortOption.priceDesc:
      case SortOption.alphabeticDesc:
        return SortType.desc;
      case SortOption.dateAsc:
      case SortOption.priceAsc:
      case SortOption.alphabeticAsc:
        return SortType.asc;
    }
  }

  SortField get sortField {
    switch (this) {
      case SortOption.dateDesc:
      case SortOption.dateAsc:
        return SortField.date;
      case SortOption.priceDesc:
      case SortOption.priceAsc:
        return SortField.price;
      case SortOption.alphabeticAsc:
      case SortOption.alphabeticDesc:
        return SortField.alphabetic;
    }
  }
}

class SortOptionsModal extends StatelessWidget {
  const SortOptionsModal({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      showDragHandle: true,
      useRootNavigator: true,
      builder: (context) => const SortOptionsModal(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrdersCubit>();
    return BaseModalBottomSheet(
      icon: Icons.sort_rounded,
      title: 'Ordenar',
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          runSpacing: 16,
          spacing: 16,
          alignment: WrapAlignment.spaceEvenly,
          runAlignment: WrapAlignment.spaceEvenly,
          children: SortOption.values
              .map((option) => OrderSortOptionItem(
                    icon: option.icon,
                    label: option.label,
                    onTap: () {
                      cubit.setSelectedSortOption(option.value);
                      cubit.toggleSortOrder(option.sortType, option.sortField);
                      Navigator.pop(context);
                    },
                    isSelected: cubit.selectedSortOption == option.value,
                  ))
              .toList(),
          // [

          // OrdersSortOptionsModal(
          //   icon: Icons.date_range,
          //   label: 'Mais Recente',
          //   onTap: () {
          //     cubit.setSelectedSortOption('Data Neg.1');
          //     cubit.toggleSortOrder(SortType.desc, SortField.date);
          //     Navigator.pop(context);
          //   },
          //   isSelected: cubit.selectedSortOption == 'Data Neg.1',
          // ),
          // OrdersSortOptionsModal(
          //   icon: Icons.date_range,
          //   label: 'Mais Antigo',
          //   onTap: () {
          //     cubit.setSelectedSortOption('Data Neg.2');
          //     cubit.toggleSortOrder(SortType.asc, SortField.date);
          //     Navigator.pop(context);
          //   },
          //   isSelected: cubit.selectedSortOption == 'Data Neg.2',
          // ),
          // OrdersSortOptionsModal(
          //   icon: Icons.attach_money,
          //   label: 'Maior Valor',
          //   onTap: () {
          //     cubit.setSelectedSortOption('Valor1');
          //     cubit.toggleSortOrder(SortType.desc, SortField.price);
          //     Navigator.pop(context);
          //   },
          //   isSelected: cubit.selectedSortOption == 'Valor1',
          // ),
          // OrdersSortOptionsModal(
          //   icon: Icons.attach_money,
          //   label: 'Menor Valor',
          //   onTap: () {
          //     cubit.setSelectedSortOption('Valor2');
          //     cubit.toggleSortOrder(SortType.asc, SortField.price);
          //     Navigator.pop(context);
          //   },
          //   isSelected: cubit.selectedSortOption == 'Valor2',
          // ),
          // OrdersSortOptionsModal(
          //   icon: Icons.sort_by_alpha,
          //   label: 'A - Z Parceiro',
          //   onTap: () {
          //     cubit.setSelectedSortOption('parceiro1');
          //     cubit.toggleSortOrder(SortType.asc, SortField.alphabetic);
          //     Navigator.pop(context);
          //   },
          //   isSelected: cubit.selectedSortOption == 'parceiro1',
          // ),
          // OrdersSortOptionsModal(
          //   icon: Icons.sort_by_alpha,
          //   label: 'Z - A Parceiro',
          //   onTap: () {
          //     cubit.setSelectedSortOption('parceiro2');
          //     cubit.toggleSortOrder(SortType.desc, SortField.alphabetic);
          //     Navigator.pop(context);
          //   },
          //   isSelected: cubit.selectedSortOption == 'parceiro2',
          // )
          // ],
        ),
      ),
    );
  }
}
