import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_state.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

/// Por qual campo do produto buscar: nome, código etc.
class SearchFilterChips extends StatelessWidget {
  const SearchFilterChips({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchBarCubit>();
    return BlocBuilder<SearchBarCubit, SearchBarState>(
      builder: (context, state) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Filtros', style: Theme.of(context).textTheme.bodySmall),
          const Gap(8),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final type in SearchProductListingType.values)
                  FilterChip(
                    selected: cubit.searchFilterType == type,
                    label: Text(type.label),
                    onSelected: (_) => cubit.setSearchFilterType(type),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
