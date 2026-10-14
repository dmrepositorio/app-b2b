// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_button.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/modules/group/presentation/bloc/group_section/group_section_cubit.dart';
import 'package:app_jspecas/modules/group/presentation/bloc/group_section/group_section_states.dart';
import 'package:app_jspecas/modules/group/presentation/widgets/group_section/group_section_item.dart';

class GroupSectionGrid extends StatelessWidget {
  final GroupSectionState state;

  const GroupSectionGrid({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (state is GroupSectionInitial || state is GroupSectionLoading) {
      return Center(
        child: SizedBox(
          height: 24,
          width: 24,
          child: CircularProgressIndicator(
            color: Theme.of(context).colorScheme.primary,
            strokeWidth: 1,
          ),
        ),
      );
    }

    if (state is GroupSectionLoaded) {
      final loadedState = state as GroupSectionLoaded;
      return GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: loadedState.groups.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 0.9,
        ),
        padding: const EdgeInsets.only(bottom: 74),
        itemBuilder: (context, index) {
          final group = loadedState.groups[index];
          return GroupSectionItem(
            group: group,
            onTap: () async {
              context.push(
                Uri(
                  path: AppRoutes.productSearch.path,
                  queryParameters: {
                    'groupSearch': 'true',
                    'query': group.name,
                  },
                ).toString(),
              );
            },
          );
        },
      );
    }

    return Center(
      child: Column(
        children: [
          Text(
            "Erro: ${(state as GroupSectionError).message}",
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          const SizedBox(
            height: 8,
          ),
          SizedBox(
            width: media.size.width / 3,
            child: BaseButton(
              child: Icon(
                Icons.replay_outlined,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
              onPressed: () {
                context.read<GroupSectionCubit>().getGroupsList();
              },
            ),
          )
        ],
      ),
    );
  }
}
