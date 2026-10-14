// Flutter imports:
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_state.dart';
import 'package:jslabs_theme/widgets/responsive/responsive_builder.dart';
import 'package:app_jspecas/core/presentation/widgets/search_bar/desktop_search_field.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_cubit.dart';

enum SearchWidgetType { icon, bar }

class Search extends StatefulWidget {
  final SearchWidgetType type;

  const Search({super.key, required this.type});

  @override
  State<Search> createState() => _SearchState();
}

class _SearchState extends State<Search> {
  late final SearchBarCubit cubit;
  late final SearchResultCubit searchResultCubit;

  @override
  void initState() {
    super.initState();

    cubit = context.read<SearchBarCubit>();
    searchResultCubit = context.read<SearchResultCubit>();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.type == SearchWidgetType.icon) {
      return IconButton(
        onPressed: () {
          context.pushNamed(AppRoutes.search.name);
        },
        padding: const EdgeInsets.only(
          top: 8,
          bottom: 8,
          right: 0,
          left: 8,
        ),
        icon: Hero(
          tag: 'search',
          child: Icon(
            Icons.search,
            color: Theme.of(context).colorScheme.primary,
            size: 30,
          ),
        ),
      );
    } else {
      return BlocConsumer<SearchBarCubit, SearchBarState>(
          listener: (context, state) async {},
          builder: (context, state) {
            return ResponsiveBuilder(
              mobileChild: SizedBox(
                height: 42,
                child: Row(
                  children: [
                    // const Gap(8),
                    Expanded(
                      child: SearchBar(
                        hintText: 'Buscar produtos',
                        hintStyle: WidgetStateProperty.all(
                          Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .secondaryContainer,
                              ),
                        ),
                        autoFocus: false,
                        focusNode: cubit.searchResultFocusNode,
                        onTap: () {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            context.pushNamed(AppRoutes.search.name);
                          });
                        },
                        onChanged: (value) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            context.pushNamed(AppRoutes.search.name);
                          });
                        },
                        controller: cubit.controller,
                        leading: Helpers.searchBarLeading(
                          cubit.productSearchType,
                          context,
                          enabled: cubit.controller.text.isNotEmpty,
                        ),
                        trailing: [
                          state is SearchBarLoaded &&
                                  state.initialQuery != null &&
                                  state.initialQuery!.isNotEmpty
                              ? GestureDetector(
                                  onTap: () {
                                    cubit.controller.clear();
                                    cubit.setInitialQuery('');
                                  },
                                  child: Icon(
                                    Icons.close,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .secondaryContainer,
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ],
                        elevation: WidgetStateProperty.all(0),
                        backgroundColor: WidgetStateProperty.all(
                          Theme.of(context).colorScheme.outline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              desktopChild: const DesktopSearchField(),
            );
          });
    }
  }
}
