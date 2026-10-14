// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flash/flash.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:

import 'package:app_jspecas/modules/region/presentation/bloc/region_selector/region_selector_cubit.dart';
import 'package:app_jspecas/modules/region/presentation/bloc/region_selector/region_selector_states.dart';
import 'package:app_jspecas/modules/region/presentation/widgets/region_selector/region_selector_item.dart';
import 'package:app_jspecas/modules/region/presentation/widgets/region_selector/region_selector_shimmer.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class RegionSelector extends StatelessWidget {
  final FlashController controller;

  const RegionSelector({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<RegionSelectorCubit>();

    return BaseModalBottomSheet(
      icon: Icons.location_on_outlined,
      title: 'Selecione a Região',
      child: BlocBuilder<RegionSelectorCubit, RegionSelectorState>(
        builder: (context, state) {
          if (state is RegionSelectorError) {
            controller.dismiss();
          }
          if (state is RegionSelectorLoading) {
            return const SizedBox(
              height: 300,
              child: RegionSelectorShimmer(
                itemCount: 15,
              ),
            );
          }
          if (state is RegionSelectorLoaded) {
            final regions = state.regions;
            return SizedBox(
              height: 300,
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: ListView.separated(
                  shrinkWrap: true,
                  controller: cubit.scrollController,
                  itemCount: regions.length,
                  itemBuilder: (context, index) {
                    final region = regions[index];
                    return RegionSelectorItem(
                      region: region,
                      isSelected: cubit.selectedRegion == region,
                      onTap: () async {
                        await cubit.selectRegion(region);
                        await cubit.animateToPreviousRegionItem(index: index);
                      },
                    );
                  },
                  separatorBuilder: (context, index) {
                    return const SizedBox(
                      height: 8,
                    );
                  },
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
