import 'package:app_jspecas/modules/order/presentation/widgets/orders/orders_sort_option_item.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

enum ProductSortOpton {
  stockAsc,
  stockDesc,
  nameAsc,
  nameDesc,
  brandAsc,
  brandDesc,
  promotion,
}

extension ProductSortOptonExtension on ProductSortOpton {
  IconData get icon {
    switch (this) {
      case ProductSortOpton.stockAsc:
        return Icons.pallet;
      case ProductSortOpton.stockDesc:
        return Icons.pallet;
      case ProductSortOpton.brandAsc:
        return Icons.store_mall_directory;
      case ProductSortOpton.brandDesc:
        return Icons.store_mall_directory;
      case ProductSortOpton.nameAsc:
        return Icons.sort_by_alpha;
      case ProductSortOpton.nameDesc:
        return Icons.sort_by_alpha;
      case ProductSortOpton.promotion:
        return Icons.local_offer;
    }
  }

  String get label {
    switch (this) {
      case ProductSortOpton.stockAsc:
        return 'Menor Estoque';
      case ProductSortOpton.stockDesc:
        return 'Maior Estoque';
      case ProductSortOpton.brandAsc:
        return 'Marca Cresc.';
      case ProductSortOpton.brandDesc:
        return 'Marca Decresc.';
      case ProductSortOpton.nameAsc:
        return 'A - Z';
      case ProductSortOpton.nameDesc:
        return 'Z - A';
      case ProductSortOpton.promotion:
        return 'Promoção';
    }
  }

  int? get tableColumnIndex {
    switch (this) {
      case ProductSortOpton.nameAsc:
        return 0;
      case ProductSortOpton.nameDesc:
        return 0;
      case ProductSortOpton.stockAsc:
        return 3;
      case ProductSortOpton.stockDesc:
        return 3;
      default:
        return null;
    }
  }
}

class ProductSortModal extends StatefulWidget {
  const ProductSortModal({super.key});

  @override
  State<ProductSortModal> createState() => _ProductSortModalState();

  static Future<void> show(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => const ProductSortModal(),
    );
  }
}

class _ProductSortModalState extends State<ProductSortModal> {
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchResultCubit>();
    return BlocBuilder<SearchResultCubit, SearchResultState>(
      builder: (context, state) {
        return BaseModalBottomSheet(
          icon: Icons.sort_rounded,
          title: 'Ordenar',
          child: SizedBox(
            width: double.infinity,
            child: GridView.builder(
              shrinkWrap: true,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 1,
              ),
              physics: const NeverScrollableScrollPhysics(),
              itemCount: ProductSortOpton.values.length,
              itemBuilder: (context, index) {
                final option = ProductSortOpton.values[index];
                return OrderSortOptionItem(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  icon: option.icon,
                  label: option.label,
                  onTap: () {
                    cubit.sortProducts(option);
                    Navigator.pop(context);
                  },
                  isSelected: cubit.sortOption == option,
                );
              },
            ),
          ),
        );
      },
    );
  }
}
