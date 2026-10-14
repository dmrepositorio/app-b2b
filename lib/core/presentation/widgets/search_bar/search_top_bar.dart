// Flutter imports:
import 'package:app_jspecas/core/presentation/widgets/search_bar/configs_indicator.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:app_jspecas/core/presentation/widgets/search_bar/home_button.dart';
import 'package:app_jspecas/core/presentation/widgets/search_bar/search.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_button.dart';

class SearchTopBar extends StatelessWidget implements PreferredSizeWidget {
  final bool showIndicator;
  final bool isSimple;
  final bool forceIcon;
  final bool isLarge;
  final Widget? title;
  final VoidCallback? onMenuPressed;

  const SearchTopBar({
    super.key,
    this.showIndicator = false,
    this.isSimple = false,
    this.forceIcon = false,
    this.isLarge = false,
    this.title,
    this.onMenuPressed,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchBarCubit>();
    return Container(
      decoration: !showIndicator || isLarge
          ? BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                if (!isLarge)
                  BoxShadow(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 4),
                  ),
              ],
              border: isLarge
                  ? Border(
                      bottom: BorderSide(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    )
                  : null,
            )
          : null,
      child: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Theme.of(context).colorScheme.surface,
        surfaceTintColor: Theme.of(context).colorScheme.surface,
        titleSpacing: 0,
        elevation: 0,
        toolbarHeight: isLarge
            ? 80
            : isSimple
                ? 56
                : 104,
        leading: isSimple
            ? Hero(
                tag: 'back_button',
                child: IconButton(
                  onPressed: () {
                    context.pop();
                    cubit.searchResultFocusNode.unfocus();
                    cubit.resetHistory();
                    cubit.controller.clear();
                  },
                  icon: Icon(
                    Icons.arrow_back,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              )
            : null,
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: isLarge
              ? MainAxisAlignment.spaceBetween
              : MainAxisAlignment.start,
          children: [
            if (!isLarge) ...[
              if (!isSimple) ...[
                const Gap(14),
                const HomeButton(),
                const Spacer(),
                const Search(
                  type: SearchWidgetType.icon,
                ),
                const Hero(
                  tag: 'order_wallet_button',
                  child: OrderWalletButton(),
                ),
              ] else ...[
                title != null
                    ? Expanded(child: title!)
                    : const SizedBox.shrink(),
                if (forceIcon) ...[
                  const Spacer(),
                  const Search(
                    type: SearchWidgetType.icon,
                  ),
                ] else ...[
                  const Expanded(
                    child: Search(
                      type: SearchWidgetType.bar,
                    ),
                  ),
                ],
                const Hero(
                  tag: 'order_wallet_button',
                  child: OrderWalletButton(),
                ),
              ],
              const Gap(10),
            ] else ...[
              Row(
                children: [
                  const Gap(18),
                  IconButton(
                    tooltip: 'Mostrar menu',
                    onPressed: onMenuPressed,
                    icon: Icon(
                      Icons.menu,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const HomeButton(),
                ],
              ),
              const Gap(10),
              LayoutBuilder(
                builder: (context, constraints) {
                  return ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: Helpers.getSearchBarWidth(context),
                    ),
                    child: const Search(
                      type: SearchWidgetType.bar,
                    ),
                  );
                },
              ),
              const Gap(10),
              const Row(
                children: [
                  ConfigsIndicator(),
                  Gap(10),
                  OrderWalletButton(),
                  Gap(18),
                ],
              )
            ],
            // const CustomSearchBar(),
          ],
        ),
        bottom: showIndicator && !isLarge
            ? PreferredSize(
                preferredSize: const Size.fromHeight(48),
                child: Container(
                  padding: const EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: 4,
                    bottom: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const ConfigsIndicator(),
                ),
              )
            : null,
      ),
    );
  }

  @override
  Size get preferredSize => isLarge
      ? const Size.fromHeight(80)
      : Size.fromHeight(!isSimple ? 104 : 56);
}
