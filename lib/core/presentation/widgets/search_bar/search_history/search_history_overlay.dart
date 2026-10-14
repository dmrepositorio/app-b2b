// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';

class SearchHistoryOverlay extends StatelessWidget {
  final OverlayPortalController dropdownController;
  final LayerLink dropdownLink;
  final VoidCallback onRemoveSearchHistory;
  final Function(String) onItemTap;
  final double? dropdownWidth;
  final Widget child;

  const SearchHistoryOverlay({
    super.key,
    required this.dropdownController,
    required this.dropdownLink,
    required this.onRemoveSearchHistory,
    required this.onItemTap,
    required this.child,
    required this.dropdownWidth,
  });

  @override
  Widget build(BuildContext context) {
    final searchBarCubit = context.read<SearchBarCubit>();

    return CompositedTransformTarget(
      link: dropdownLink,
      child: OverlayPortal(
        controller: dropdownController,
        overlayChildBuilder: (context) {
          return CompositedTransformFollower(
            link: dropdownLink,
            targetAnchor: Alignment.bottomLeft,
            offset: const Offset(0, 10),
            child: TapRegion(
              onTapOutside: (event) {
                dropdownController.hide();
                FocusManager.instance.primaryFocus?.unfocus();
              },
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: Container(
                  width: dropdownWidth,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: searchBarCubit.searchHistory.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        onTap: () async {
                          onItemTap(
                              searchBarCubit.searchHistory[index].product);
                          dropdownController.hide();
                          await searchBarCubit.updateHistory(
                            productSearchHistory: searchBarCubit.searchHistory,
                          );
                        },
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                searchBarCubit.searchHistory[index].product,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                            IconButton(
                                icon: Icon(
                                  Icons.close_rounded,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .secondaryContainer,
                                  size: 20,
                                ),
                                onPressed: () async {
                                  await searchBarCubit.removeSearchHistory(
                                    productSearchHistory:
                                        searchBarCubit.searchHistory[index],
                                  );
                                  onRemoveSearchHistory();
                                }),
                          ],
                        ),
                        leading: Icon(
                          Icons.history_rounded,
                          color:
                              Theme.of(context).colorScheme.secondaryContainer,
                          size: 20,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        },
        child: child,
      ),
    );
  }
}
