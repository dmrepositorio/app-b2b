// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:app_jspecas/core/presentation/widgets/search_bar/search_history/search_history_overlay.dart';

// ignore: must_be_immutable
class AnimatedSearchBar extends StatefulWidget {
  final double iconSize;
  final TextEditingController controller;
  final VoidCallback? onTap;
  final Function(String)? onSubmitted;

  const AnimatedSearchBar({
    super.key,
    this.onTap,
    this.onSubmitted,
    required this.controller,
    this.iconSize = 28,
  });

  @override
  State<AnimatedSearchBar> createState() => _AnimatedSearchBarState();
}

class _AnimatedSearchBarState extends State<AnimatedSearchBar> {
  final ValueNotifier<FocusNode> _focusNode =
      ValueNotifier<FocusNode>(FocusNode());

  final ValueNotifier<double> _width = ValueNotifier<double>(50);

  final OverlayPortalController dropdownController = OverlayPortalController();

  final LayerLink dropdownLink = LayerLink();

  @override
  void initState() {
    _focusNode.value.addListener(
      () {
        Future.delayed(Duration.zero, () {
          if (_focusNode.value.hasFocus) {
            setState(() {
              _width.value = 200;
              dropdownController.show();
            });
          } else {
            setState(() {
              _width.value = 50;
              dropdownController.hide();
            });
          }
        });
      },
    );

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final searchBarCubit = context.read<SearchBarCubit>();
    return ValueListenableBuilder(
      valueListenable: _focusNode,
      builder: (context, value, child) {
        return SearchHistoryOverlay(
          dropdownController: dropdownController,
          dropdownLink: dropdownLink,
          dropdownWidth: 220,
          onItemTap: (value) {
            widget.controller.text = value;
            widget.onSubmitted != null ? widget.onSubmitted!(value) : null;
          },
          onRemoveSearchHistory: () {
            //TODO: find better way to update the search history
            setState(() {});
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            height: double.infinity,
            width: _width.value,
            // padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color:
                  value.hasFocus ? Theme.of(context).colorScheme.outline : null,
              borderRadius: BorderRadius.circular(50),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: widget.controller,
                      focusNode: value,
                      style: Theme.of(context).textTheme.bodySmall,
                      onSubmitted: (value) {
                        widget.onSubmitted != null
                            ? widget.onSubmitted!(value)
                            : null;
                        searchBarCubit.addSearchHistory(query: value);
                      },
                      onTap: () {
                        if (!dropdownController.isShowing) {
                          dropdownController.show();
                        }
                      },
                      decoration: InputDecoration(
                        isDense: true,
                        isCollapsed: value.hasFocus,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                        border: InputBorder.none,
                        hintText: 'Buscar produtos',
                      ),
                    ),
                  ),
                  GestureDetector(
                    child: Icon(
                      Icons.search_rounded,
                      color: value.hasFocus
                          ? Theme.of(context).colorScheme.secondaryContainer
                          : Theme.of(context).colorScheme.primary,
                      size: widget.iconSize,
                    ),
                    onTap: () {
                      if (!value.hasFocus) {
                        value.requestFocus();
                      } else {
                        widget.onTap != null ? widget.onTap!() : null;
                      }
                    },
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
