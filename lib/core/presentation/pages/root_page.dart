// Dart imports:
import 'dart:convert';
import 'dart:developer';

// Flutter imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/pages/orders_page.dart';
import 'package:jslabs_theme/widgets/root/mobile_stores_model.dart';
import 'package:jslabs_theme/widgets/root/mobile_stores.dart';
import 'package:app_jspecas/core/firebase/domain/usecases/remote_config.dart';
import 'package:app_jspecas/core/presentation/widgets/chat/chat_button.dart';
import 'package:jslabs_theme/widgets/root/mobile_stores_bottom_sheet.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:jslabs_theme/widgets/bottom_bar/bottom_bar_item.dart';

import 'package:app_jspecas/core/presentation/widgets/search_bar/search_top_bar.dart';
import 'package:app_jspecas/core/presentation/widgets/so_chrome_scaffold.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/routes/so_route_chrome.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

class RootPage extends StatefulWidget {
  final Widget child;

  const RootPage({
    super.key,
    required this.child,
  });

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  bool _isRailExtended = (getIt<MenuCubit>().user?.profile?.isB2B ?? false);
  bool _isShowingModal = false;
  late final FirebaseRemoteConfig? _remoteConfig;
  MobileStores? _mobileStores;

  bool _allowWebMobile = false;
  final List<BottomBarItem> tabs = [
    BottomBarItem(
      path: AppRoutes.home.path,
      icon: const Icon(
        Icons.space_dashboard_outlined,
      ),
      label: 'Início',
    ),
    BottomBarItem(
      path: AppRoutes.orders.path,
      icon: (getIt<MenuCubit>().user?.profile?.isB2B ?? false)
          ? const Icon(Icons.shopping_cart_outlined)
          : const Icon(Icons.list_alt_rounded),
      label: (getIt<MenuCubit>().user?.profile?.isB2B ?? false)
          ? 'Carrinhos'
          : 'Pedidos',
    ),
    if ((getIt<MenuCubit>().user?.profile?.isB2B ?? false))
      BottomBarItem(
        path: AppRoutes.completedOrders.path,
        icon: const Icon(
          Icons.list_alt_rounded,
        ),
        label: 'Concluídos',
      ),
    BottomBarItem(
      path: AppRoutes.favorites.path,
      icon: const Icon(
        Icons.favorite_border_outlined,
      ),
      label: 'Favoritos',
    ),
    BottomBarItem(
      path: AppRoutes.menu.path,
      icon: const Icon(
        Icons.account_circle_outlined,
      ),
      label: 'Menu',
    )
  ];

  int? get _currentIndex => _locationToTabIndex(
        GoRouterState.of(context).uri.toString(),
      );

  int? _locationToTabIndex(String location) {
    log('Location: ${GoRouterState.of(context).fullPath}');
    //print the current font family
    final int index = tabs.indexWhere(
      (element) => location == element.path,
    );

    return index < 0 ? null : index;
  }

  @override
  void initState() {
    _remoteConfig = getIt<RemoteConfig>().call(NoParams()).fold(
      (l) {
        log('Error: $l');
        return null;
      },
      (r) => r,
    );
    if (_remoteConfig == null) {
      return;
    }
    _allowWebMobile = _remoteConfig.getBool('ALLOW_MOBILE_WEB_ACCESS');

    if (_remoteConfig.getString('MOBILE_WEB_STORES_LINKS').isEmpty) {
      return;
    }
    _mobileStores = MobileStoresModel.fromJson(
      jsonDecode(_remoteConfig.getString('MOBILE_WEB_STORES_LINKS')),
    );

    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        log('Current font family: ${Theme.of(context).textTheme.bodyMedium?.fontFamily}');
      },
    );

    super.initState();
  }

  @override
  void didChangeDependencies() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_allowWebMobile &&
          MaterialTheme.getScreenSize(context) == ScreenSize.compact &&
          kIsWeb &&
          !_isShowingModal &&
          _mobileStores != null) {
        _isShowingModal = true;
        MobileStoresBottomSheet.show(
          context,
          mobileStores: _mobileStores!,
        ).then(
          (value) {
            _isShowingModal = false;
          },
        );
      }
    });

    super.didChangeDependencies();
  }

  void _onItemTapped(int tabIndex, {bool isRail = false}) {
    if (isRail) {
      while (context.canPop()) {
        context.pop();
      }
    }

    if (tabIndex != _currentIndex) {
      final path = tabs[tabIndex].path;
      if (path == AppRoutes.orders.path) {
        getIt<OrdersCubit>().setOrdersPageType(OrdersPageType.pending);
      } else if (path == AppRoutes.completedOrders.path) {
        getIt<OrdersCubit>().setOrdersPageType(OrdersPageType.completed);
      }

      context.go(path);
    }
  }

  void toggleRail() {
    setState(() {
      _isRailExtended = !_isRailExtended;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isCompact =
        MaterialTheme.getScreenSize(context) == ScreenSize.compact;
    final routeState = GoRouterState.of(context);
    final spec = soChromeFor(
      name: routeState.name,
      location: routeState.uri.path,
    );
    PreferredSizeWidget? chromeBar;
    if (!isCompact) {
      chromeBar = SearchTopBar(
        showIndicator: true,
        onMenuPressed: toggleRail,
        isLarge: true,
      );
    } else if (spec.hasChrome) {
      chromeBar = SoHeader(
        title: spec.title,
        kind: spec.kind,
        showBack: spec.showBack,
        onBack: () {
          if (context.canPop()) context.pop();
        },
        actions: soBuildHeaderActions(context, spec),
      );
    }

    return ChatButton(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: chromeBar,
        body: MaterialTheme.getScreenSize(context) == ScreenSize.compact
            ? widget.child
            : Row(
                children: [
                  Theme(
                    data: ThemeData.light().copyWith(
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      splashFactory: NoSplash.splashFactory,
                      navigationRailTheme: NavigationRailThemeData(
                        selectedLabelTextStyle:
                            Theme.of(context).textTheme.bodySmall,
                        unselectedLabelTextStyle:
                            Theme.of(context).textTheme.bodySmall,
                        elevation: 3,
                        selectedIconTheme: IconThemeData(
                          color: _currentIndex != null
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context)
                                  .colorScheme
                                  .secondaryContainer,
                        ),
                        unselectedIconTheme: IconThemeData(
                          color:
                              Theme.of(context).colorScheme.secondaryContainer,
                        ),
                      ),
                    ),
                    child: NavigationRail(
                      useIndicator: false,
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      extended: _isRailExtended,
                      destinations: [
                        NavigationRailDestination(
                          icon: Tooltip(
                              message: !_isRailExtended ? 'Início' : '',
                              child:
                                  const Icon(Icons.space_dashboard_outlined)),
                          label: Text(
                            'Início',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        NavigationRailDestination(
                          icon: Tooltip(
                              message: !_isRailExtended
                                  ? (getIt<MenuCubit>().user?.profile?.isB2B ??
                                          false)
                                      ? 'Pedidos em Andamento'
                                      : 'Pedidos'
                                  : '',
                              child: (getIt<MenuCubit>().user?.profile?.isB2B ??
                                      false)
                                  ? const Icon(Icons.shopping_cart_outlined)
                                  : const Icon(Icons.list_alt_rounded)),
                          label: Text(
                            (getIt<MenuCubit>().user?.profile?.isB2B ?? false)
                                ? 'Pedidos em Andamento'
                                : 'Pedidos',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        if ((getIt<MenuCubit>().user?.profile?.isB2B ?? false))
                          NavigationRailDestination(
                            icon: Tooltip(
                                message: !_isRailExtended
                                    ? 'Pedidos Concluídos'
                                    : '',
                                child: const Icon(Icons.list_alt_rounded)),
                            label: Text(
                              'Pedidos Concluídos',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        NavigationRailDestination(
                          icon: Tooltip(
                            message: !_isRailExtended ? 'Favoritos' : '',
                            child: const Icon(Icons.favorite_border_outlined),
                          ),
                          label: Text(
                            'Favoritos',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        NavigationRailDestination(
                          disabled: true,
                          icon: const Icon(Icons.account_circle_outlined,
                              color: Colors.transparent),
                          label: Text(
                            'Menu',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: Colors.transparent),
                          ),
                        ),
                      ],
                      selectedIndex: _currentIndex ?? 0,
                      onDestinationSelected: (int tabIndex) =>
                          _onItemTapped(tabIndex, isRail: true),
                      trailing: Expanded(
                        child: Align(
                          alignment: Alignment.bottomLeft,
                          child: AnimatedCrossFade(
                            duration: const Duration(milliseconds: 200),
                            crossFadeState: _isRailExtended
                                ? CrossFadeState.showFirst
                                : CrossFadeState.showSecond,
                            layoutBuilder: (topChild, topChildKey, bottomChild,
                                    bottomChildKey) =>
                                topChild,
                            firstChild: SizedBox(
                              width: 256,
                              child: ListTile(
                                leading: Icon(
                                  Icons.account_circle_outlined,
                                  color: _currentIndex == 3
                                      ? Theme.of(context).colorScheme.primary
                                      : Theme.of(context)
                                          .colorScheme
                                          .secondaryContainer,
                                ),
                                title: Text(
                                  'Menu',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                onTap: () {
                                  context.go(AppRoutes.menu.path);
                                },
                              ),
                            ),
                            secondChild: IconButton(
                              tooltip: 'Perfil',
                              icon: Icon(
                                Icons.account_circle_outlined,
                                color: _currentIndex == 3
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context)
                                        .colorScheme
                                        .secondaryContainer,
                              ),
                              onPressed: () {
                                context.go(AppRoutes.menu.path);
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  Expanded(
                    child: widget.child,
                  ),
                ],
              ),
        backgroundColor: Theme.of(context).colorScheme.surfaceDim,
        bottomNavigationBar: isCompact
            ? SoFooter(
                kind: spec.kind,
                items: soBuildHomeFooterItems(
                  context,
                  location: routeState.uri.path,
                ),
              )
            : null,
        // resizeToAvoidBottomInset: false,
      ),
    );
  }
}
