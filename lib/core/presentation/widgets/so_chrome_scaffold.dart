// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:go_router/go_router.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/routes/so_route_chrome.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/pages/orders_page.dart';

const _homeTabIcons = <String, IconData>{
  'home': Icons.home_outlined,
  'search': Icons.search,
  'sales': Icons.point_of_sale_outlined,
  'orders': Icons.receipt_long_outlined,
  'menu': Icons.person_outline,
};

/// Dock home: home / search / sales / orders / menu. `go` nas rotas existentes.
List<SoFooterItem> soBuildHomeFooterItems(
  BuildContext context, {
  required String location,
}) {
  return [
    for (final tab in soHomeTabRoutes)
      SoFooterItem(
        id: tab.$1,
        label: tab.$2,
        icon: _homeTabIcons[tab.$1] ?? Icons.circle_outlined,
        active: soHomeTabActive(location, tab.$3),
        onTap: () {
          if (tab.$3 == AppRoutes.orders.path) {
            getIt<OrdersCubit>().setOrdersPageType(OrdersPageType.pending);
          }
          final router = GoRouter.of(context);
          // Busca = sub: push, não go — home fica no stack.
          if (tab.$1 == 'search') {
            final here = location.split('?').first;
            if (here == tab.$3 || here.startsWith('${tab.$3}/')) return;
            router.push(tab.$3);
            return;
          }
          router.go(tab.$3);
        },
      ),
  ];
}

/// Confirm/cancel só quando o host já tem os callbacks — sem API nova na page.
List<SoFooterItem> soBuildConfirmCancelItems({
  VoidCallback? onConfirm,
  VoidCallback? onCancel,
}) {
  if (onConfirm == null && onCancel == null) return const [];
  return [
    if (onCancel != null)
      SoFooterItem(
        id: 'cancel',
        label: 'Cancelar',
        icon: Icons.close,
        onTap: onCancel,
      ),
    if (onConfirm != null)
      SoFooterItem(
        id: 'confirm',
        label: 'Confirmar',
        icon: Icons.check,
        onTap: onConfirm,
      ),
  ];
}

List<SoHeaderAction> soBuildHeaderActions(
  BuildContext context,
  SoRouteChrome spec,
) {
  if (spec.kind != SoPageKind.home) return const [];
  return [
    SoHeaderAction(
      id: 'more',
      icon: Icons.more_horiz,
      label: 'Mais',
      onTap: () => GoRouter.of(context).go(AppRoutes.menu.path),
    ),
  ];
}

List<SoFooterItem> soBuildFooterItems(
  BuildContext context,
  SoRouteChrome spec, {
  required String location,
  VoidCallback? onConfirm,
  VoidCallback? onCancel,
}) {
  return switch (spec.footer) {
    SoChromeFooter.tabs => soBuildHomeFooterItems(context, location: location),
    SoChromeFooter.confirmCancel => soBuildConfirmCancelItems(
        onConfirm: onConfirm,
        onCancel: onCancel,
      ),
    SoChromeFooter.context || SoChromeFooter.none => const [],
  };
}

/// Header/footer a partir de [SoRouteChrome]. Evita AppBar solto por página.
class SoChromeScaffold extends StatelessWidget {
  const SoChromeScaffold({
    super.key,
    required this.spec,
    required this.body,
    this.actions = const [],
    this.footerItems = const [],
    this.onBack,
    this.backgroundColor,
  });

  final SoRouteChrome spec;
  final Widget body;
  final List<SoHeaderAction> actions;
  final List<SoFooterItem> footerItems;
  final VoidCallback? onBack;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: spec.hasChrome
          ? SoHeader(
              title: spec.title,
              kind: spec.kind,
              showBack: spec.showBack,
              onBack: onBack,
              actions: actions,
            )
          : null,
      body: body,
      bottomNavigationBar: footerItems.isEmpty
          ? null
          : SoFooter(items: footerItems, kind: spec.kind),
    );
  }
}
