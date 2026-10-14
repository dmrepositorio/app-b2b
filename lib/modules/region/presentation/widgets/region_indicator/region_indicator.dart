// Dart imports:
import 'dart:developer';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flash/flash_helper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:app_jspecas/modules/region/presentation/bloc/region_selector/region_selector_cubit.dart';
import 'package:app_jspecas/modules/region/presentation/bloc/region_selector/region_selector_states.dart';
import 'package:app_jspecas/modules/region/presentation/widgets/region_indicator/widgets/region_indicator_icon.dart';
import 'package:app_jspecas/modules/region/presentation/widgets/region_indicator/widgets/region_indicator_text.dart';
import 'package:app_jspecas/modules/region/presentation/widgets/region_selector/region_selector.dart';

class RegionIndicator extends StatelessWidget {
  const RegionIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RegionSelectorCubit>();
    return BlocConsumer<RegionSelectorCubit, RegionSelectorState>(
      listener: (context, state) async {
        // if (state is RegionSelectorError) {
        //   context.showFlash<bool>(
        //     duration: const Duration(seconds: 10),
        //     builder: (context, controller) {
        //       return CustomBar(
        //         title: state.title,
        //         message: state.message,
        //         icon: LucideIcons.ban,
        //         controller: controller,
        //       );
        //     },
        //   );
        // }
      },
      builder: (context, state) {
        log('RegionIndicator: ${state.runtimeType}');
        if (state is RegionSelectorInitial ||
            cubit.regions.isEmpty ||
            (state is RegionSelectorError && cubit.regions.isNotEmpty)) {
          cubit.reset();
        }

        return GestureDetector(
          onTap: () async {
            if (state is RegionSelectorError) {
              cubit.reset(manual: true);
            }

            if (state is RegionSelectorLoading) {
              return;
            }

            cubit.animateToPreviousRegionItem(
              index: cubit.regions
                  .indexOf(cubit.selectedRegion ?? cubit.regions[0]),
            );

            context.showFlash<bool>(
              persistent: true,
              barrierDismissible: true,
              barrierColor:
                  Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              builder: (context, controller) {
                return RegionSelector(
                  controller: controller,
                );
              },
            );
          },
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.location_on_outlined,
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              const SizedBox(
                width: 8,
              ),
              RegionIndicatorText(
                state: state,
              ),
              const SizedBox(
                width: 8,
              ),
              RegionIndicatorIcon(
                state: state,
              ),
            ],
          ),
        );
      },
    );
  }
}
