// Dart imports:

// Dart imports:
import 'dart:developer';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flash/flash_helper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:app_jspecas/modules/group/presentation/bloc/group_section/group_section_cubit.dart';
import 'package:app_jspecas/modules/group/presentation/bloc/group_section/group_section_states.dart';
import 'package:app_jspecas/modules/group/presentation/widgets/group_section/group_section_grid.dart';

class GroupSection extends StatelessWidget {
  const GroupSection({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<GroupSectionCubit>();
    return BlocConsumer<GroupSectionCubit, GroupSectionState>(
      listener: (context, state) async {
        if (state is GroupSectionError) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.showFlash<bool>(
              duration: const Duration(seconds: 10),
              builder: (context, controller) {
                return CustomBar(
                  title: state.title,
                  message: state.message,
                  icon: Icons.warning_amber_rounded,
                  controller: controller,
                );
              },
            );
          });
        }
      },
      builder: (context, state) {
        log('GroupList: ${state.runtimeType}');
        if (state is GroupSectionInitial) {
          cubit.getGroupsList();
        }

        return Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: Text(
                'Categorias',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const SizedBox(
              height: 12,
            ),
            GroupSectionGrid(
              state: state,
            ),
          ],
        );
      },
    );
  }
}
