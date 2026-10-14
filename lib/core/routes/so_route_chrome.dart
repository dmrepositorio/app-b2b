// Package imports:
import 'package:app_jspecas/core/ui/social_ui.dart';

// Project imports:
import 'package:app_jspecas/core/routes/app_routes.dart';

enum SoChromeHeader { none, menu, back }

/// E3: home=tabs · sub=ações da página · interact=confirmar/cancelar.
enum SoChromeFooter { none, tabs, context, confirmCancel }

/// Spec de chrome por rota. Fonte única para título/kind — pages não inventam AppBar.
class SoRouteChrome {
  const SoRouteChrome({
    required this.routeName,
    required this.kind,
    required this.title,
    required this.header,
    required this.footer,
  });

  final String routeName;
  final SoPageKind kind;
  final String title;
  final SoChromeHeader header;
  final SoChromeFooter footer;

  bool get hasChrome => header != SoChromeHeader.none;

  bool get showBack => header == SoChromeHeader.back;
}

const _auth = SoRouteChrome(
  routeName: 'signIn',
  kind: SoPageKind.home,
  title: 'Entrar',
  header: SoChromeHeader.none,
  footer: SoChromeFooter.none,
);

const _byName = <String, SoRouteChrome>{
  'signIn': _auth,
  'signUp': SoRouteChrome(
    routeName: 'signUp',
    kind: SoPageKind.sub,
    title: 'Criar conta PJ',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.none,
  ),
  'password': SoRouteChrome(
    routeName: 'password',
    kind: SoPageKind.sub,
    title: 'Nova senha',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.none,
  ),
  'dashboard': SoRouteChrome(
    routeName: 'dashboard',
    kind: SoPageKind.home,
    title: 'Início',
    header: SoChromeHeader.menu,
    footer: SoChromeFooter.tabs,
  ),
  'home': SoRouteChrome(
    routeName: 'home',
    kind: SoPageKind.home,
    title: 'Início',
    header: SoChromeHeader.menu,
    footer: SoChromeFooter.tabs,
  ),
  'search': SoRouteChrome(
    routeName: 'search',
    kind: SoPageKind.sub,
    title: 'Busca',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.context,
  ),
  'productSearch': SoRouteChrome(
    routeName: 'productSearch',
    kind: SoPageKind.sub,
    title: 'Resultados',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.context,
  ),
  'productDetails': SoRouteChrome(
    routeName: 'productDetails',
    kind: SoPageKind.sub,
    title: 'Produto',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.context,
  ),
  'productImageDetails': SoRouteChrome(
    routeName: 'productImageDetails',
    kind: SoPageKind.sub,
    title: 'Imagem',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.none,
  ),
  'stock': SoRouteChrome(
    routeName: 'stock',
    kind: SoPageKind.sub,
    title: 'Produtos',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.context,
  ),
  'sales': SoRouteChrome(
    routeName: 'sales',
    kind: SoPageKind.home,
    title: 'Vendas',
    header: SoChromeHeader.menu,
    footer: SoChromeFooter.tabs,
  ),
  'salesOrders': SoRouteChrome(
    routeName: 'salesOrders',
    kind: SoPageKind.sub,
    title: 'Pedidos',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.context,
  ),
  'orders': SoRouteChrome(
    routeName: 'orders',
    kind: SoPageKind.home,
    title: 'Pedidos',
    header: SoChromeHeader.menu,
    footer: SoChromeFooter.tabs,
  ),
  'completedOrders': SoRouteChrome(
    routeName: 'completedOrders',
    kind: SoPageKind.sub,
    title: 'Concluídos',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.context,
  ),
  'orderWallet': SoRouteChrome(
    routeName: 'orderWallet',
    kind: SoPageKind.interact,
    title: 'Carrinho',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.confirmCancel,
  ),
  'orderWalletEmpty': SoRouteChrome(
    routeName: 'orderWalletEmpty',
    kind: SoPageKind.interact,
    title: 'Carrinho',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.confirmCancel,
  ),
  'orderHeader': SoRouteChrome(
    routeName: 'orderHeader',
    kind: SoPageKind.interact,
    title: 'Checkout',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.confirmCancel,
  ),
  'orderDetails': SoRouteChrome(
    routeName: 'orderDetails',
    kind: SoPageKind.sub,
    title: 'Pedido',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.context,
  ),
  'completedOrderDetails': SoRouteChrome(
    routeName: 'completedOrderDetails',
    kind: SoPageKind.sub,
    title: 'Pedido',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.context,
  ),
  'menu': SoRouteChrome(
    routeName: 'menu',
    kind: SoPageKind.home,
    title: 'Menu',
    header: SoChromeHeader.menu,
    footer: SoChromeFooter.tabs,
  ),
  'customersList': SoRouteChrome(
    routeName: 'customersList',
    kind: SoPageKind.sub,
    title: 'Clientes',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.context,
  ),
  'customerForm': SoRouteChrome(
    routeName: 'customerForm',
    kind: SoPageKind.interact,
    title: 'Cliente',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.confirmCancel,
  ),
  'customerCreation': SoRouteChrome(
    routeName: 'customerCreation',
    kind: SoPageKind.interact,
    title: 'Novo parceiro',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.confirmCancel,
  ),
  'visits': SoRouteChrome(
    routeName: 'visits',
    kind: SoPageKind.sub,
    title: 'Visitas',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.context,
  ),
  'visitRegistrations': SoRouteChrome(
    routeName: 'visitRegistrations',
    kind: SoPageKind.sub,
    title: 'Cadastros de visita',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.context,
  ),
  'profile': SoRouteChrome(
    routeName: 'profile',
    kind: SoPageKind.sub,
    title: 'Perfil',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.context,
  ),
  'accountExclusion': SoRouteChrome(
    routeName: 'accountExclusion',
    kind: SoPageKind.interact,
    title: 'Excluir conta',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.confirmCancel,
  ),
  'favorites': SoRouteChrome(
    routeName: 'favorites',
    kind: SoPageKind.sub,
    title: 'Favoritos',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.context,
  ),
  'companyHome': SoRouteChrome(
    routeName: 'companyHome',
    kind: SoPageKind.sub,
    title: 'Empresa',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.context,
  ),
  'companyRegister': SoRouteChrome(
    routeName: 'companyRegister',
    kind: SoPageKind.interact,
    title: 'Cadastro empresa',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.confirmCancel,
  ),
  'webViewPage': SoRouteChrome(
    routeName: 'webViewPage',
    kind: SoPageKind.sub,
    title: 'Web',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.none,
  ),
};

/// Abas home do shell mobile (GoRouter). Ordem fixa.
const soHomeTabRoutes = <(String id, String name, String path)>[
  ('home', 'Início', '/home'),
  ('search', 'Busca', '/search'),
  ('sales', 'Vendas', '/sales'),
  ('orders', 'Pedidos', '/pedidos'),
  ('menu', 'Menu', '/menu'),
];

const _byPath = <String, String>{
  '/signIn': 'signIn',
  '/signUp': 'signUp',
  '/password': 'password',
  '/dashboard': 'dashboard',
  '/home': 'home',
  '/search': 'search',
  '/search/productSearch': 'productSearch',
  '/search/productSearch/productDetails': 'productDetails',
  '/search/productSearch/productDetails/productImageDetails':
      'productImageDetails',
  '/produtos': 'stock',
  '/sales': 'sales',
  '/vendas/pedidos': 'salesOrders',
  '/pedidos': 'orders',
  '/pedidos-concluidos': 'completedOrders',
  '/orderWallet': 'orderWallet',
  '/orderWalletEmpty': 'orderWalletEmpty',
  '/orderHeader': 'orderHeader',
  '/orderDetails': 'orderDetails',
  '/completedOrderDetails': 'completedOrderDetails',
  '/menu': 'menu',
  '/clientes': 'customersList',
  '/clientes/novo': 'customerForm',
  '/customerCreation': 'customerCreation',
  '/visitas': 'visits',
  '/visitas/cadastros': 'visitRegistrations',
  '/profile': 'profile',
  '/favorites': 'favorites',
  '/empresa': 'companyHome',
  '/empresa/cadastro': 'companyRegister',
  '/webViewPage': 'webViewPage',
};

SoRouteChrome soChromeFor({String? name, String? location}) {
  if (name != null) {
    final hit = _byName[name];
    if (hit != null) return hit;
  }
  final path = location?.split('?').first;
  if (path != null && path.isNotEmpty) {
    final named = _byPath[path];
    if (named != null) return _byName[named]!;
    var bestKey = '';
    for (final key in _byPath.keys) {
      if (path == key || path.startsWith('$key/')) {
        if (key.length > bestKey.length) bestKey = key;
      }
    }
    if (bestKey.isNotEmpty) return _byName[_byPath[bestKey]!]!;
  }
  return const SoRouteChrome(
    routeName: 'unknown',
    kind: SoPageKind.sub,
    title: '',
    header: SoChromeHeader.back,
    footer: SoChromeFooter.none,
  );
}

SoRouteChrome soChromeForRoute(AppRoute route) => soChromeFor(name: route.name);

/// `/` sem sessão → signIn. Logado: mobile dashboard, web home.
/// Path (não `uri.toString`) pra `/?x` não furar o gate.
String? soSlashRedirect({
  required String path,
  required bool authenticated,
  required bool web,
}) {
  if (path != '/') return null;
  if (!authenticated) return AppRoutes.signIn.path;
  return web ? AppRoutes.home.webPath : AppRoutes.dashboard.path;
}

bool soHomeTabActive(String location, String path) {
  final loc = location.split('?').first;
  return loc == path || loc.startsWith('$path/');
}
