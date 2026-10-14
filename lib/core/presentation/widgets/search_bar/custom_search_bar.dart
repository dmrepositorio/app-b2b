// Flutter imports:
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:app_jspecas/core/presentation/widgets/search_bar/search_history/search_history_overlay.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_cubit.dart';

@Deprecated('Use SearchPage instead')
class CustomSearchBar extends StatefulWidget {
  const CustomSearchBar({
    super.key,
  });

  @override
  State<CustomSearchBar> createState() => _CustomSearchBarState();
}

@Deprecated('Use SearchPage instead')
class _CustomSearchBarState extends State<CustomSearchBar> {
  late final SearchBarCubit searchBarCubit;

  final FocusNode _focusNode = FocusNode();
  final OverlayPortalController _dropdownController = OverlayPortalController();
  final LayerLink _dropdownLink = LayerLink();

  double? _dropdownWidth;

  @override
  void initState() {
    super.initState();

    searchBarCubit = context.read<SearchBarCubit>();

    _focusNode.addListener(() {
      setState(() {
        if (_focusNode.hasFocus) {
          _dropdownController.show();
          // searchBarCubit.isTyping = true;
        } else {
          _dropdownController.hide();
          // searchBarCubit.isTyping = false;
        }
      });
    });

    if (searchBarCubit.shouldRequestFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        onTextFieldTap(context);
        _focusNode.requestFocus();
        searchBarCubit.shouldRequestFocus = false;
      });
    }
  }

  void onTextFieldTap(BuildContext context) {
    setState(() {
      final double textFieldWidth = context.size?.width ?? 0;
      _dropdownWidth = textFieldWidth;
    });
  }

  @override
  Widget build(BuildContext context) {
    final searchResultCubit = context.read<SearchResultCubit>();

    return Expanded(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(50),
        child: SearchHistoryOverlay(
          dropdownController: _dropdownController,
          dropdownLink: _dropdownLink,
          dropdownWidth: _dropdownWidth,
          onItemTap: (value) {
            if (!searchBarCubit.validateQuery(value)) return;
            searchResultCubit.searchProductsV2(
              type: searchBarCubit.searchFilterType,
              query: value,
            );

            while (context.canPop()) {
              context.pop();
            }
            context.push(
              Uri(
                path: AppRoutes.productSearch.path,
                queryParameters: {'query': value},
              ).toString(),
            );
          },
          onRemoveSearchHistory: () {
            setState(() {});
          },
          child: TextField(
            controller: searchBarCubit.controller,
            focusNode: _focusNode,
            // onTapOutside: (event) {
            //   FocusManager.instance.primaryFocus?.unfocus();
            // },
            onTap: () {
              onTextFieldTap(context);
              if (!_dropdownController.isShowing) {
                _dropdownController.show();
              }
            },
            onSubmitted: (value) {
              if (!searchBarCubit.validateQuery(value)) return;
              searchResultCubit.searchProductsV2(
                type: searchBarCubit.searchFilterType,
                query: value,
              );

              while (context.canPop()) {
                context.pop();
              }
              context.push(
                Uri(
                  path: AppRoutes.productSearch.path,
                  queryParameters: {'query': value},
                ).toString(),
              );
            },
            textAlign: TextAlign.start,
            textAlignVertical: TextAlignVertical.center,
            decoration: InputDecoration(
              hintText: _focusNode.hasFocus ? 'Buscar produtos' : 'Buscar',
              hintStyle: Theme.of(context).textTheme.bodySmall,
              prefixIcon: Icon(
                Icons.search_rounded,
                color: Theme.of(context).colorScheme.secondaryContainer,
                size: 24,
              ),
              fillColor: Theme.of(context).colorScheme.outline,
              filled: true,
              isDense: true,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              suffixIcon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(
                    scale: animation,
                    child: child,
                  );
                },
                child: DropdownButton<SearchProductListingType>(
                  value: searchBarCubit.searchFilterType,
                  padding: const EdgeInsets.only(right: 4),
                  underline: const SizedBox.shrink(),
                  icon: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Theme.of(context).colorScheme.secondaryContainer,
                  ),
                  onChanged: (value) {
                    setState(() {
                      searchBarCubit.searchFilterType = value!;
                    });
                  },
                  alignment: Alignment.centerRight,
                  items: SearchProductListingType.values
                      .map(
                        (e) => DropdownMenuItem<SearchProductListingType>(
                          value: e,
                          child: Text(
                            e.name,
                            textAlign: TextAlign.end,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color:
                                      Theme.of(context).colorScheme.onSurface,
                                ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
