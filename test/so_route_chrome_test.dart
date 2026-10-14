import 'package:flutter_test/flutter_test.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/routes/so_route_chrome.dart';

void main() {
  test('E5 kinds: busca/produto sub, checkout interact, home tabs', () {
    expect(soChromeFor(name: 'search').kind, SoPageKind.sub);
    expect(soChromeFor(name: 'productDetails').kind, SoPageKind.sub);
    expect(soChromeFor(name: 'stock').kind, SoPageKind.sub);
    expect(soChromeFor(name: 'orderWallet').kind, SoPageKind.interact);
    expect(soChromeFor(name: 'orderHeader').kind, SoPageKind.interact);
    expect(soChromeFor(name: 'dashboard').kind, SoPageKind.home);
    expect(soChromeFor(name: 'home').header, SoChromeHeader.menu);
    expect(soChromeFor(name: 'search').header, SoChromeHeader.back);
    expect(soChromeFor(name: 'orderWallet').footer, SoChromeFooter.confirmCancel);
    expect(soChromeForRoute(AppRoutes.profile).kind, SoPageKind.sub);
    expect(soChromeFor(name: 'customersList').kind, SoPageKind.sub);
    expect(soChromeFor(name: 'visits').kind, SoPageKind.sub);
    expect(soChromeFor(name: 'salesOrders').kind, SoPageKind.sub);
  });

  test('home tabs: home search sales orders menu', () {
    expect(
      soHomeTabRoutes.map((t) => t.$1).toList(),
      ['home', 'search', 'sales', 'orders', 'menu'],
    );
    expect(soChromeFor(name: 'home').kind, SoPageKind.home);
    expect(soChromeFor(name: 'sales').kind, SoPageKind.home);
    expect(soChromeFor(name: 'orders').kind, SoPageKind.home);
    expect(soChromeFor(name: 'menu').kind, SoPageKind.home);
    expect(soChromeFor(name: 'companyRegister').kind, SoPageKind.interact);
    expect(soChromeFor(name: 'companyHome').showBack, isTrue);
  });

  test('path prefix: nested product stays sub', () {
    final chrome = soChromeFor(
      location: '/search/productSearch/productDetails?x=1',
    );
    expect(chrome.routeName, 'productDetails');
    expect(chrome.kind, SoPageKind.sub);
  });

  test('slash redirect: auth gate, no loop dest', () {
    expect(
      soSlashRedirect(path: '/', authenticated: false, web: false),
      AppRoutes.signIn.path,
    );
    expect(
      soSlashRedirect(path: '/', authenticated: false, web: true),
      AppRoutes.signIn.path,
    );
    expect(
      soSlashRedirect(path: '/', authenticated: true, web: false),
      AppRoutes.dashboard.path,
    );
    expect(
      soSlashRedirect(path: '/', authenticated: true, web: true),
      AppRoutes.home.webPath,
    );
    expect(
      soSlashRedirect(path: '/signIn', authenticated: false, web: false),
      isNull,
    );
    expect(
      soSlashRedirect(path: '/dashboard', authenticated: true, web: false),
      isNull,
    );
  });

  test('signIn has no chrome', () {
    final chrome = soChromeFor(name: 'signIn');
    expect(chrome.hasChrome, isFalse);
    expect(chrome.footer, SoChromeFooter.none);
  });

  test('search is sub with back, not home chrome', () {
    final chrome = soChromeFor(name: 'search');
    expect(chrome.kind, SoPageKind.sub);
    expect(chrome.showBack, isTrue);
    expect(chrome.header, SoChromeHeader.back);
    expect(soHomeTabRoutes.length, 5);
  });
}
