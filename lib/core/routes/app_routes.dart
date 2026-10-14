class AppRoute {
  final String name;
  final String path;
  final String webPath;

  const AppRoute({
    required this.name,
    required this.path,
    required this.webPath,
  });
}

class AppRoutes {
  static const signIn = AppRoute(
    name: 'signIn',
    path: '/signIn',
    webPath: '/signIn',
  );

  static const home = AppRoute(
    name: 'home',
    path: '/home',
    webPath: '/home',
  );

  static const dashboard = AppRoute(
    name: 'dashboard',
    path: '/dashboard',
    webPath: '/dashboard',
  );

  static const customersList = AppRoute(
    name: 'customersList',
    path: '/clientes',
    webPath: '/clientes',
  );

  static const customerForm = AppRoute(
    name: 'customerForm',
    path: '/clientes/novo',
    webPath: '/clientes/novo',
  );

  static const visits = AppRoute(
    name: 'visits',
    path: '/visitas',
    webPath: '/visitas',
  );

  /// Fichas de cadastro levantadas em visita — o que era o Google Forms.
  /// Caminho próprio para não colidir com `visits`, que é a agenda.
  static const visitRegistrations = AppRoute(
    name: 'visitRegistrations',
    path: '/visitas/cadastros',
    webPath: '/visitas/cadastros',
  );

  /// Consulta de produto e estoque (API B2B). Nome próprio para não colidir
  /// com o módulo `product` antigo, que aponta para as rotas da JS Peças.
  static const stock = AppRoute(
    name: 'stock',
    path: '/produtos',
    webPath: '/produtos',
  );

  /// Pedidos do fluxo novo (API B2B). Nome próprio para não colidir com
  /// `orders`/`sales`, que ainda apontam para o módulo antigo.
  /// Caminho próprio: `AppRoutes.orders`, do módulo antigo, já ocupa
  /// `/pedidos`, e dois GoRoute com o mesmo path se atropelam.
  static const salesOrders = AppRoute(
    name: 'salesOrders',
    path: '/vendas/pedidos',
    webPath: '/vendas/pedidos',
  );

  /// Painel e cadastro da empresa (B2B).
  static const companyHome = AppRoute(
    name: 'companyHome',
    path: '/empresa',
    webPath: '/empresa',
  );

  static const companyRegister = AppRoute(
    name: 'companyRegister',
    path: '/empresa/cadastro',
    webPath: '/empresa/cadastro',
  );

  static const sales = AppRoute(
    name: 'sales',
    path: '/sales',
    webPath: '/sales',
  );

  static const orders = AppRoute(
    name: 'orders',
    path: '/pedidos',
    webPath: '/pedidos',
  );

  static const completedOrders = AppRoute(
    name: 'completedOrders',
    path: '/pedidos-concluidos',
    webPath: '/pedidos-concluidos',
  );

  static const orderDetails = AppRoute(
    name: 'orderDetails',
    path: '/orderDetails',
    webPath: ':id',
  );

  static const completedOrderDetails = AppRoute(
    name: 'completedOrderDetails',
    path: '/completedOrderDetails',
    webPath: ':id',
  );

  static const orderHeader = AppRoute(
    name: 'orderHeader',
    path: '/orderHeader',
    webPath: '/orderHeader',
  );

  static const orderWallet = AppRoute(
    name: 'orderWallet',
    path: '/orderWallet',
    webPath: ':id',
  );

  static const orderWalletEmpty = AppRoute(
    name: 'orderWalletEmpty',
    path: '/orderWalletEmpty',
    webPath: '/pedidos/carrinho',
  );

  static const menu = AppRoute(
    name: 'menu',
    path: '/menu',
    webPath: '/menu',
  );

  static const search = AppRoute(
    name: 'search',
    path: '/search',
    webPath: '/search',
  );

  static const productSearch = AppRoute(
    name: 'productSearch',
    path: 'productSearch',
    webPath: 'productSearch',
  );

  static const webProductSearch = AppRoute(
    name: 'webProductSearch',
    path: '/busca',
    webPath: 'webProductSearch',
  );

  static const productDetails = AppRoute(
    name: 'productDetails',
    path: 'productDetails',
    webPath: 'productDetails',
  );

  static const webProductDetails = AppRoute(
    name: 'webProductDetails',
    path: '/produto',
    webPath: ':id',
  );

  static const productImageDetails = AppRoute(
    name: 'productImageDetails',
    path: 'productImageDetails',
    webPath: 'productImageDetails',
  );

  static const webProductImageDetails = AppRoute(
    name: 'webProductImageDetails',
    path: '/imagem',
    webPath: 'imagem',
  );

  static const webOrderWallet = AppRoute(
    name: 'webOrderWallet',
    path: '/pedido',
    webPath: ':id/carrinho',
  );

  static const customerCreation = AppRoute(
    name: 'customerCreation',
    path: '/customerCreation',
    webPath: 'criar-parceiro',
  );

  static const signUp = AppRoute(
    name: 'signUp',
    path: '/signUp',
    webPath: '/registrar',
  );

  static const webSignUp = AppRoute(
    name: 'webSignUp',
    path: 'registrar',
    webPath: '/registrar',
  );

  static const password = AppRoute(
    name: 'password',
    path: '/password',
    webPath: 'nova-senha',
  );

  static const webPassword = AppRoute(
    name: 'webPassword',
    path: '/nova-senha',
    webPath: '/nova-senha',
  );

  static const genericWebView = AppRoute(
    name: 'webViewPage',
    path: '/webViewPage',
    webPath: '/webViewPage',
  );

  static const profile = AppRoute(
    name: 'profile',
    path: '/profile',
    webPath: '/profile',
  );

  static const profileWeb = AppRoute(
    name: 'profileWeb',
    path: 'perfil',
    webPath: '/profileWeb',
  );

  static const accountExclusion = AppRoute(
    name: 'accountExclusion',
    path: 'accountExclusion',
    webPath: 'accountExclusion',
  );

  static const accountExclusionWeb = AppRoute(
    name: 'accountExclusionWeb',
    path: 'exclusao-de-conta',
    webPath: 'accountExclusionWeb',
  );

  static const favorites = AppRoute(
    name: 'favorites',
    path: '/favorites',
    webPath: '/favorites',
  );

  static const webFavorites = AppRoute(
    name: 'webFavorites',
    path: '/favoritos',
    webPath: '/favoritos',
  );
}
