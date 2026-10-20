// Dart imports:
import 'dart:developer';

// Flutter imports:
import 'package:app_jspecas/modules/auth/presentation/pages/password_page.dart';
import 'package:app_jspecas/modules/auth/presentation/pages/sign_up_page.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/retrieve_customer.dart';
import 'package:app_jspecas/modules/user/presentation/pages/account_exclusion_page.dart';
import 'package:app_jspecas/modules/user/presentation/pages/profile_page.dart';
import 'package:app_jspecas/modules/favorite/presentation/pages/favorites_page.dart';
import 'package:app_jspecas/modules/webview/presentation/pages/generic_web_view_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/presentation/pages/not_found_page.dart';
import 'package:app_jspecas/core/presentation/pages/root_page.dart';
import 'package:app_jspecas/core/presentation/pages/search_page.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/routes/so_route_chrome.dart';
import 'package:app_jspecas/core/routes/transitions/fade_in_route.dart';
import 'package:app_jspecas/core/routes/transitions/slide_in_route.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:app_jspecas/modules/auth/presentation/pages/sign_in_page.dart';
import 'package:app_jspecas/modules/customer/presentation/pages/customer_creation_page.dart';
import 'package:app_jspecas/modules/home/presentation/pages/home_page.dart';
import 'package:app_jspecas/modules/menu/presentation/pages/menu_page.dart';
import 'package:app_jspecas/modules/order/domain/entities/active_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/retrieve_active_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/save_active_order.dart';
import 'package:app_jspecas/modules/order/presentation/pages/order_header_page.dart';
import 'package:app_jspecas/modules/order/presentation/pages/order_page.dart';
import 'package:app_jspecas/modules/order/presentation/pages/order_wallet_empty_page.dart';
import 'package:app_jspecas/modules/order/presentation/pages/order_wallet_page.dart';
import 'package:app_jspecas/modules/order/presentation/pages/orders_page.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/pages/product_details_page.dart';
import 'package:app_jspecas/modules/product/presentation/pages/product_image_details_page.dart';
import 'package:app_jspecas/modules/product/presentation/pages/search_result_page.dart';
import 'package:app_jspecas/modules/customer/presentation/pages/customer_form_page.dart';
import 'package:app_jspecas/modules/customer/presentation/pages/customers_list_page.dart';
import 'package:app_jspecas/modules/dashboard/presentation/pages/dashboard_page.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/sales_page.dart';
import 'package:app_jspecas/modules/visit/presentation/pages/visits_page.dart';
import 'package:app_jspecas/modules/visit_registration/presentation/pages/visit_registrations_page.dart';
import 'package:app_jspecas/modules/stock/presentation/pages/stock_page.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/sales_orders_page.dart';
import 'package:app_jspecas/modules/company/presentation/pages/company_dashboard_page.dart';
import 'package:app_jspecas/modules/company/presentation/pages/company_register_page.dart';

extension AppRouterExtension on GoRouter {
  bool canPassPathParametersInMobile(AppRoute route) {
    return (route.path.contains(':id') ||
        (kIsWeb && route.webPath.contains(':id')));
  }

  void pushRoute(
    AppRoute route, {
    Map<String, String> pathParameters = const {},
    Map<String, dynamic> queryParameters = const {},
    Object? extra,
  }) {
    final MediaQueryData data = MediaQueryData.fromView(
        WidgetsBinding.instance.platformDispatcher.views.single);

    try {
      AppRoute currentRoute = Helpers.getCurrentPlatformRoute(route);

      if (kIsWeb && data.size.width > 600) {
        log('[WEB] Navigating with path parameters: $pathParameters, query parameters: $queryParameters, extra: $extra');

        pushNamed(
          currentRoute.name,
          pathParameters: pathParameters,
          queryParameters: queryParameters,
          extra: extra,
        );
      } else {
        log('[MOBILE] Navigating with path parameters: $pathParameters, query parameters: $queryParameters, extra: $extra');

        //if the route is mobile any path parameter needs to be converted to an extra
        if (pathParameters.isNotEmpty) {
          extra = <String, dynamic>{
            ...pathParameters,
            if (extra != null) ...extra as Map<String, dynamic>,
          };
        }

        pushNamed(
          currentRoute.name,
          pathParameters:
              canPassPathParametersInMobile(currentRoute) ? pathParameters : {},
          extra: extra,
        );
      }
    } catch (e) {
      log('Error on PushRoute: $e');
    }
  }

  void pushRouteReplacement(
    AppRoute route, {
    Map<String, String> pathParameters = const {},
    Map<String, dynamic> queryParameters = const {},
    Object? extra,
  }) {
    final MediaQueryData data = MediaQueryData.fromView(
        WidgetsBinding.instance.platformDispatcher.views.single);
    AppRoute currentRoute = Helpers.getCurrentPlatformRoute(route);
    if (kIsWeb && data.size.width > 600) {
      log('Navigating to ${route.webPath}');
      pushReplacementNamed(
        currentRoute.name,
        pathParameters: pathParameters,
        queryParameters: queryParameters,
        extra: extra,
      );
    } else {
      log('Navigating to ${route.path}');

      //if the route is mobile any path parameter needs to be converted to an extra
      if (pathParameters.isNotEmpty) {
        extra = <String, dynamic>{
          ...pathParameters,
          if (extra != null) ...extra as Map<String, dynamic>,
        };
      }

      pushReplacementNamed(
        currentRoute.name,
        pathParameters:
            canPassPathParametersInMobile(currentRoute) ? pathParameters : {},
        extra: extra,
      );
    }
  }

  void goToRoute(
    AppRoute route, {
    Map<String, String> pathParameters = const {},
    Map<String, dynamic> queryParameters = const {},
    Object? extra,
  }) {
    final MediaQueryData data = MediaQueryData.fromView(
        WidgetsBinding.instance.platformDispatcher.views.single);
    AppRoute currentRoute = Helpers.getCurrentPlatformRoute(route);
    if (kIsWeb && data.size.width > 600) {
      log('Navigating to ${route.webPath}');
      goNamed(currentRoute.name);
    } else {
      log('Navigating to ${route.path}');

      //if the route is mobile any path parameter needs to be converted to an extra
      if (pathParameters.isNotEmpty) {
        extra = <String, dynamic>{
          ...pathParameters,
          if (extra != null) ...extra as Map<String, dynamic>,
        };
      }

      goNamed(
        currentRoute.name,
        pathParameters:
            canPassPathParametersInMobile(currentRoute) ? pathParameters : {},
        extra: extra,
      );
    }
  }
}

class AuthObserver extends NavigatorObserver {
  final List<String> _permittedRoutes = [
    AppRoutes.signIn.name,
    AppRoutes.signUp.name,
    AppRoutes.password.name,
    AppRoutes.webSignUp.name,
    AppRoutes.webPassword.name,
  ];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (!getIt<SignInCubit>().isAuthenticated() &&
        !_permittedRoutes.contains(route.settings.name) &&
        route.settings.name != null) {
      log('[AuthObserver] Unauthorized route: ${route.settings.name}');
      GoRouter.of(route.navigator!.context).goNamed(AppRoutes.signIn.name);
    }
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {}

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didRemove(route, previousRoute);
    log('Route removed: ${route.settings.name}');
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    log('Route replaced: ${newRoute!.settings.name}');
  }
}

class AppRouter {
  static final MediaQueryData data = MediaQueryData.fromView(
      WidgetsBinding.instance.platformDispatcher.views.single);

  static bool get isMobileWeb {
    return kIsWeb && data.size.width <= 600;
  }

  static Widget placeholderPage(BuildContext context, {String? title}) {
    return SafeArea(
      top: false,
      child: Scaffold(
        // appBar: const SearchTopBar(
        //   showRegionIndicator: true,
        // ),
        body: Container(
          width: double.infinity,
          color: Theme.of(context).colorScheme.surfaceDim,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title ?? 'Placeholder',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              // ElevatedButton(
              //   onPressed: () async {
              //     // final response = await getIt<GetProductById>()
              //     //     .call(GetProductByIdParams(id: '440594'));

              //     // final response =
              //     // await getIt<GetProducts>().call(GetProductsParams(page: 1));

              //     // log(response.toString());
              //   },
              //   child: const Text('Test'),
              // )
            ],
          ),
        ),
      ),
    );
  }

  static GoRouter getRouter({BuildContext? context}) {
    log('Getting router: context: $context');
    if (!kIsWeb) {
      return _mobileRouter();
    }

    return _webRouter();
  }

  static GoRouter _mobileRouter() {
    final rootNavigatorKey = GlobalKey<NavigatorState>(
      debugLabel: 'root',
    );
    final shellNavigatorKey = GlobalKey<NavigatorState>(
      debugLabel: 'shell',
    );
    final signInCubit = getIt<SignInCubit>();
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: signInCubit.isAuthenticated()
          ? AppRoutes.dashboard.path
          : AppRoutes.signIn.path,
      redirect: (context, state) {
        return soSlashRedirect(
          path: state.uri.path,
          authenticated: signInCubit.isAuthenticated(),
          web: false,
        );
      },
      debugLogDiagnostics: true,
      routes: [
        //If there is a onboarding screen, it should be the first route
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.signIn.name,
          path: AppRoutes.signIn.path,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: SignInPage(),
          ),
        ),
        // Fora do ShellRoute: o dashboard tem o próprio rodapé.
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.dashboard.name,
          path: AppRoutes.dashboard.path,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: DashboardPage(),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.customersList.name,
          path: AppRoutes.customersList.path,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: CustomersListPage(),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.customerForm.name,
          path: AppRoutes.customerForm.path,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: CustomerFormPage(),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.visits.name,
          path: AppRoutes.visits.path,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: VisitsPage(),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.visitRegistrations.name,
          path: AppRoutes.visitRegistrations.path,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: VisitRegistrationsPage(),
          ),
        ),
        // Fora do ShellRoute, como a de visitas: o menu do dashboard empurra a
        // página inteira, e ela tem AppBar própria.
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.stock.name,
          path: AppRoutes.stock.path,
          pageBuilder: (context, state) {
            final extra = state.extra;
            final term = extra is Map
                ? extra['term'] as String?
                : state.uri.queryParameters['q'];
            return NoTransitionPage(
              child: StockPage(
                initialTerm: term,
                ofertas: extra is Map && extra['ofertas'] == true,
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.salesOrders.name,
          path: AppRoutes.salesOrders.path,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: SalesOrdersPage(),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.companyHome.name,
          path: AppRoutes.companyHome.path,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: CompanyDashboardPage(),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.companyRegister.name,
          path: AppRoutes.companyRegister.path,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: CompanyRegisterPage(),
          ),
        ),
        GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            name: AppRoutes.genericWebView.name,
            path: AppRoutes.genericWebView.webPath,
            pageBuilder: (context, state) {
              final url = (state.extra as Map)['url'] as String?;
              final showTopBar = (state.extra as Map)['showTopBar'] as bool?;
              return NoTransitionPage(
                child: GenericWebViewPage(
                  urlDestination: url,
                  showTopBar: showTopBar ?? true,
                ),
              );
            }),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.signUp.name,
          path: AppRoutes.signUp.path,
          pageBuilder: (context, state) => FadeInRoute(
            child: const SignUpPage(),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.password.name,
          path: AppRoutes.password.path,
          pageBuilder: (context, state) => FadeInRoute(
            child: const PasswordPage(),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.orderWallet.name,
          path: AppRoutes.orderWallet.path,
          pageBuilder: (context, state) {
            if (state.extra == null) {
              return NoTransitionPage(
                child: placeholderPage(context, title: 'Order Wallet'),
              );
            }
            final orderId = (state.extra as Map)['id'] as String?;

            return SlideInRoute(
              child: OrderWalletPage(
                orderId: (orderId != null && orderId.isNotEmpty)
                    ? int.parse(orderId)
                    : null,
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.orderHeader.name,
          path: AppRoutes.orderHeader.path,
          pageBuilder: (context, state) => SlideInRoute(
            child: const OrderHeaderPage(),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.customerCreation.name,
          path: AppRoutes.customerCreation.path,
          pageBuilder: (context, state) {
            final fromHome =
                state.extra != null && (state.extra as Map)['fromHome'] == true;

            return SlideInRoute(
              child: CustomerCreationPage(
                fromHome: fromHome,
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.orderDetails.name,
          path: AppRoutes.orderDetails.path,
          pageBuilder: (context, state) {
            if (state.extra == null) {
              return NoTransitionPage(
                child: placeholderPage(context),
              );
            }
            final orderId = (state.extra as Map)['id'] as String?;
            final clearancesLength =
                (state.extra as Map)['clearancesLength'] as String?;

            if (orderId == null) {
              return NoTransitionPage(
                child: placeholderPage(context),
              );
            }
            return SlideInRoute(
              child: OrderPage(
                orderId: int.parse(orderId),
                clearancesLength: int.parse(clearancesLength ?? '0'),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.profile.name,
          path: AppRoutes.profile.path,
          pageBuilder: (context, state) {
            return SlideInRoute(
              child: const ProfilePage(),
            );
          },
          routes: [
            GoRoute(
              parentNavigatorKey: rootNavigatorKey,
              name: AppRoutes.accountExclusion.name,
              path: AppRoutes.accountExclusion.path,
              pageBuilder: (context, state) {
                return SlideInRoute(
                  child: const AccountExclusionPage(),
                );
              },
            ),
          ],
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.search.name,
          path: AppRoutes.search.path,
          pageBuilder: (context, state) => FadeInRoute(
            child: const SearchPage(),
          ),
          routes: [
            GoRoute(
              parentNavigatorKey: rootNavigatorKey,
              name: AppRoutes.productSearch.name,
              path: AppRoutes.productSearch.path,
              pageBuilder: (context, state) {
                return FadeInRoute(
                  child: SearchResultPage(
                    query: state.uri.queryParameters['query'],
                    queryType: state.uri.queryParameters['queryType'],
                    isRedirect: state.uri.queryParameters['redirect'] == 'true',
                    redirectValue: state.uri.queryParameters['redirectValue'],
                  ),
                );
              },
              routes: [
                GoRoute(
                  parentNavigatorKey: rootNavigatorKey,
                  name: AppRoutes.productDetails.name,
                  path: AppRoutes.productDetails.path,
                  pageBuilder: (context, state) {
                    log('Extra: ${state.extra}');
                    if (state.extra == null) {
                      return NoTransitionPage(
                        child: placeholderPage(context),
                      );
                    }

                    final triggerModal = state.extra != null &&
                            (state.extra as Map)['triggerModal'] != null
                        ? (state.extra as Map)['triggerModal'] as bool
                        : false;

                    final productId = (state.extra as Map)['id'] as String;
                    return FadeInRoute(
                      child: ProductDetailsPage(
                        productId: productId,
                        triggerModal: triggerModal,
                      ),
                    );
                  },
                  routes: [
                    GoRoute(
                      parentNavigatorKey: rootNavigatorKey,
                      name: AppRoutes.productImageDetails.name,
                      path: AppRoutes.productImageDetails.path,
                      pageBuilder: (context, state) {
                        if (state.extra == null) {
                          return NoTransitionPage(
                            child: placeholderPage(context),
                          );
                        }
                        final product =
                            (state.extra as Map)['product'] as Product;
                        final imageIndex =
                            (state.extra as Map)['imageIndex'] as int;
                        return FadeInRoute(
                          child: ProductImageDetailsPage(
                            product: product,
                            imageIndex: imageIndex,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        ShellRoute(
          navigatorKey: shellNavigatorKey,
          builder: (context, state, child) {
            return RootPage(child: child);
          },
          routes: [
            GoRoute(
              parentNavigatorKey: shellNavigatorKey,
              name: AppRoutes.home.name,
              path: AppRoutes.home.path,
              pageBuilder: (context, state) => const NoTransitionPage(
                child: HomePage(),
              ),
            ),
            GoRoute(
              parentNavigatorKey: shellNavigatorKey,
              name: AppRoutes.favorites.name,
              path: AppRoutes.favorites.path,
              pageBuilder: (context, state) => const NoTransitionPage(
                child: FavoritesPage(),
              ),
            ),
            GoRoute(
              parentNavigatorKey: shellNavigatorKey,
              name: AppRoutes.sales.name,
              path: AppRoutes.sales.path,
              pageBuilder: (context, state) => const NoTransitionPage(
                child: SalesPage(),
              ),
            ),
            GoRoute(
              parentNavigatorKey: shellNavigatorKey,
              name: AppRoutes.orders.name,
              path: AppRoutes.orders.path,
              pageBuilder: (context, state) => const NoTransitionPage(
                child: OrdersPage(
                  type: OrdersPageType.pending,
                ),
              ),
            ),
            GoRoute(
              parentNavigatorKey: shellNavigatorKey,
              name: AppRoutes.completedOrders.name,
              path: AppRoutes.completedOrders.path,
              pageBuilder: (context, state) => const NoTransitionPage(
                child: OrdersPage(
                  type: OrdersPageType.completed,
                ),
              ),
            ),
            GoRoute(
              parentNavigatorKey: shellNavigatorKey,
              name: AppRoutes.menu.name,
              path: AppRoutes.menu.path,
              pageBuilder: (context, state) => const NoTransitionPage(
                child: MenuPage(),
              ),
            ),
          ],
        ),

        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.completedOrderDetails.name,
          path: AppRoutes.completedOrderDetails.path,
          pageBuilder: (context, state) {
            if (state.extra == null) {
              return NoTransitionPage(
                child: placeholderPage(context),
              );
            }

            final orderId = (state.extra as Map)['id'];

            final clearancesLength =
                (state.extra as Map)['clearancesLength'] != null
                    ? int.parse((state.extra as Map)['clearancesLength']!)
                    : 0;

            if (MaterialTheme.getScreenSize(context) == ScreenSize.compact) {
              return SlideInRoute(
                child: OrderPage(
                  orderId: int.parse(orderId!),
                  clearancesLength: clearancesLength,
                ),
              );
            }

            return NoTransitionPage(
              child: OrderPage(
                orderId: int.parse(orderId!),
                clearancesLength: clearancesLength,
              ),
            );
          },
        ),
      ],
    );
  }

  static GoRouter _webRouter() {
    final rootNavigatorKey = GlobalKey<NavigatorState>(
      debugLabel: 'webRoot',
    );
    final shellNavigatorKey = GlobalKey<NavigatorState>(
      debugLabel: 'webShell',
    );

    final signInCubit = getIt<SignInCubit>();

    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: signInCubit.isAuthenticated()
          ? AppRoutes.home.webPath
          : AppRoutes.signIn.webPath,
      observers: [
        AuthObserver(),
      ],
      errorPageBuilder: (context, state) {
        if (state.error is GoException) {
          final error = state.error as GoException;

          return FadeInRoute(
            child: NotFoundPage(
              message: error.message,
            ),
          );
        }

        return FadeInRoute(
          child: placeholderPage(
            context,
            title: 'Error: ${state.error}',
          ),
        );
      },
      redirect: (context, state) {
        final slash = soSlashRedirect(
          path: state.uri.path,
          authenticated: signInCubit.isAuthenticated(),
          web: true,
        );
        if (slash != null) return slash;

        if (state.uri.toString().contains('/pedidos//carrinho')) {
          return AppRoutes.orderWalletEmpty.webPath;
        }

        // final isAuthenticated = context.read<SignInCubit>().isAuthenticated();

        // if (state.uri.toString() == AppRoutes.signIn.path) {
        //   return isAuthenticated ? AppRoutes.home.path : null;
        // }

        return null;
      },
      debugLogDiagnostics: true,
      routes: [
        //If there is a onboarding screen, it should be the first route
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.signIn.name,
          path: AppRoutes.signIn.webPath,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: SignInPage(),
          ),
        ),
        // Mesma rota no web: o SignInPage é compartilhado e redireciona para cá.
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.dashboard.name,
          path: AppRoutes.dashboard.webPath,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: DashboardPage(),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.visits.name,
          path: AppRoutes.visits.webPath,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: VisitsPage(),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.visitRegistrations.name,
          path: AppRoutes.visitRegistrations.webPath,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: VisitRegistrationsPage(),
          ),
        ),
        GoRoute(
          name: AppRoutes.salesOrders.name,
          path: AppRoutes.salesOrders.webPath,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: SalesOrdersPage(),
          ),
        ),
        GoRoute(
          name: AppRoutes.companyHome.name,
          path: AppRoutes.companyHome.webPath,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: CompanyDashboardPage(),
          ),
        ),
        GoRoute(
          name: AppRoutes.companyRegister.name,
          path: AppRoutes.companyRegister.webPath,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: CompanyRegisterPage(),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.webSignUp.name,
          path: AppRoutes.webSignUp.webPath,
          pageBuilder: (context, state) => FadeInRoute(
            child: const SignUpPage(),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.webPassword.name,
          path: AppRoutes.webPassword.path,
          pageBuilder: (context, state) => FadeInRoute(
            child: const PasswordPage(),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.orderHeader.name,
          path: AppRoutes.orderHeader.webPath,
          pageBuilder: (context, state) => SlideInRoute(
            child: const OrderHeaderPage(),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.search.name,
          path: AppRoutes.search.webPath,
          pageBuilder: (context, state) => FadeInRoute(
            child: const SearchPage(),
          ),
          routes: [
            GoRoute(
              parentNavigatorKey: rootNavigatorKey,
              name: AppRoutes.productSearch.name,
              path: AppRoutes.productSearch.webPath,
              pageBuilder: (context, state) {
                return FadeInRoute(
                  child: SearchResultPage(
                    query: state.uri.queryParameters['query'],
                  ),
                );
              },
              routes: [
                GoRoute(
                  parentNavigatorKey: rootNavigatorKey,
                  name: AppRoutes.productDetails.name,
                  path: AppRoutes.productDetails.webPath,
                  pageBuilder: (context, state) {
                    log('Extra: ${state.extra}');
                    log('Path parameters: ${state.pathParameters}');
                    if (state.extra == null) {
                      return NoTransitionPage(
                        child: placeholderPage(context),
                      );
                    }

                    final triggerModal = state.extra != null &&
                            (state.extra as Map)['triggerModal'] != null
                        ? (state.extra as Map)['triggerModal'] as bool
                        : false;

                    final productId = (state.pathParameters['id'] != null)
                        ? state.pathParameters['id']
                        : null;

                    return FadeInRoute(
                      child: ProductDetailsPage(
                        productId: productId ?? '',
                        triggerModal: triggerModal,
                      ),
                    );
                  },
                  routes: [
                    GoRoute(
                      parentNavigatorKey: rootNavigatorKey,
                      name: AppRoutes.productImageDetails.name,
                      path: AppRoutes.productImageDetails.webPath,
                      pageBuilder: (context, state) {
                        if (state.extra == null) {
                          return NoTransitionPage(
                            child: placeholderPage(context),
                          );
                        }

                        final product =
                            (state.extra as Map)['product'] as Product;
                        final imageIndex =
                            (state.extra as Map)['imageIndex'] as int;

                        return FadeInRoute(
                          child: ProductImageDetailsPage(
                            product: product,
                            imageIndex: imageIndex,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        ShellRoute(
          navigatorKey: shellNavigatorKey,
          builder: (context, state, child) {
            return RootPage(child: child);
          },
          routes: [
            GoRoute(
              parentNavigatorKey: shellNavigatorKey,
              name: 'produtos',
              path: '/produtos',
              pageBuilder: (context, state) {
                return const NoTransitionPage(
                  child: HomePage(),
                );
              },
              routes: [
                GoRoute(
                  parentNavigatorKey:
                      isMobileWeb ? rootNavigatorKey : shellNavigatorKey,
                  name: AppRoutes.webProductSearch.name,
                  path: 'busca',
                  pageBuilder: (context, state) {
                    late final String? query;
                    late final String productType;

                    late final bool isRedirect;
                    late final String? redirectValue;
                    late final String? queryType;

                    productType = state.uri.queryParameters['tipo_produto'] ??
                        ProductSearchType.all.value;

                    if (state.uri.queryParameters.isNotEmpty) {
                      query = state.uri.queryParameters['termo'];

                      queryType = state.uri.queryParameters['tipo_busca'];
                      isRedirect =
                          state.uri.queryParameters['redirect'] == 'true';
                      redirectValue =
                          state.uri.queryParameters['redirectValue'];
                    } else if (state.extra != null) {
                      query = (state.extra as Map)['termo'] as String?;
                      queryType = (state.extra as Map)['tipo_busca'] as String?;

                      isRedirect = (state.extra as Map)['redirect'] == 'true';
                      redirectValue =
                          (state.extra as Map)['redirectValue'] as String?;
                    } else {
                      query = '';
                      queryType = 'query';
                      isRedirect = false;
                      redirectValue = '';
                    }

                    return FadeInRoute(
                      child: SearchResultPage(
                        query: query,
                        productSearchType: ProductSearchType.values.firstWhere(
                            (element) => element.value == productType),
                        queryType: queryType,
                        isRedirect: isRedirect,
                        redirectValue: redirectValue,
                      ),
                    );
                  },
                ),
                GoRoute(
                  parentNavigatorKey:
                      isMobileWeb ? rootNavigatorKey : shellNavigatorKey,
                  name: AppRoutes.webProductDetails.name,
                  path: AppRoutes.webProductDetails.webPath,
                  pageBuilder: (context, state) {
                    if (state.pathParameters['id'] == null) {
                      return NoTransitionPage(
                        child: placeholderPage(context),
                      );
                    }

                    final triggerModal = state.extra != null &&
                            (state.extra as Map)['triggerModal'] != null
                        ? (state.extra as Map)['triggerModal'] as bool
                        : false;

                    final reloadPdp = state.extra != null &&
                            (state.extra as Map)['reloadPdp'] != null
                        ? (state.extra as Map)['reloadPdp'] as bool
                        : false;

                    final String productId = state.pathParameters['id'] ?? '1';
                    log('Product ID: $productId');
                    return FadeInRoute(
                      child: ProductDetailsPage(
                        productId: productId,
                        triggerModal: triggerModal,
                        reloadPdp: reloadPdp,
                      ),
                    );
                  },
                  routes: [
                    GoRoute(
                      parentNavigatorKey: rootNavigatorKey,
                      name: AppRoutes.webProductImageDetails.name,
                      path: AppRoutes.webProductImageDetails.webPath,
                      pageBuilder: (context, state) {
                        if (state.extra == null) {
                          GoRouter.of(context).pushReplacement(
                            Helpers.getPreviousUrlPath(context),
                          );
                        }

                        late final Product product;
                        late final int imageIndex;

                        try {
                          product = (state.extra as Map)['product'] as Product;
                          imageIndex =
                              (state.extra as Map)['imageIndex'] as int;
                        } catch (e) {
                          GoRouter.of(context).pushReplacement(
                            Helpers.getPreviousUrlPath(context),
                          );
                        }

                        return FadeInRoute(
                          child: ProductImageDetailsPage(
                            product: product,
                            imageIndex: imageIndex,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
            GoRoute(
              parentNavigatorKey: shellNavigatorKey,
              name: AppRoutes.home.name,
              path: AppRoutes.home.webPath,
              pageBuilder: (context, state) => const NoTransitionPage(
                child: HomePage(),
              ),
            ),
            GoRoute(
              parentNavigatorKey: shellNavigatorKey,
              name: AppRoutes.favorites.name,
              path: AppRoutes.favorites.webPath,
              pageBuilder: (context, state) => const NoTransitionPage(
                child: FavoritesPage(),
              ),
            ),
            GoRoute(
              parentNavigatorKey: shellNavigatorKey,
              name: AppRoutes.sales.name,
              path: AppRoutes.sales.webPath,
              pageBuilder: (context, state) => const NoTransitionPage(
                child: SalesPage(),
              ),
            ),
            GoRoute(
              parentNavigatorKey: shellNavigatorKey,
              name: AppRoutes.orders.name,
              path: AppRoutes.orders.webPath,
              pageBuilder: (context, state) {
                return const NoTransitionPage(
                  child: OrdersPage(type: OrdersPageType.pending),
                );
              },
              routes: [
                GoRoute(
                  parentNavigatorKey:
                      isMobileWeb ? rootNavigatorKey : shellNavigatorKey,
                  name: AppRoutes.orderWalletEmpty.name,
                  path: 'carrinho',
                  pageBuilder: (context, state) {
                    if (MaterialTheme.getScreenSize(context) ==
                        ScreenSize.compact) {
                      return SlideInRoute(
                        child: const OrderWalletEmptyPage(),
                      );
                    }

                    return const NoTransitionPage(
                      child: OrderWalletEmptyPage(),
                    );
                  },
                ),
                GoRoute(
                  parentNavigatorKey:
                      isMobileWeb ? rootNavigatorKey : shellNavigatorKey,
                  name: AppRoutes.orderDetails.name,
                  path: ':id',
                  pageBuilder: (context, state) {
                    if (state.pathParameters.isEmpty) {
                      return NoTransitionPage(
                        child: placeholderPage(context),
                      );
                    }

                    final orderId = state.pathParameters['id'];

                    final clearancesLength =
                        state.uri.queryParameters['clearancesLength'] != null
                            ? int.parse(
                                state.uri.queryParameters['clearancesLength']!)
                            : 0;

                    if (MaterialTheme.getScreenSize(context) ==
                        ScreenSize.compact) {
                      return SlideInRoute(
                        child: OrderPage(
                          orderId: int.parse(orderId!),
                          clearancesLength: clearancesLength,
                        ),
                      );
                    }

                    return NoTransitionPage(
                      child: OrderPage(
                        orderId: int.parse(orderId!),
                        clearancesLength: clearancesLength,
                      ),
                    );
                  },
                ),
                GoRoute(
                  parentNavigatorKey:
                      isMobileWeb ? rootNavigatorKey : shellNavigatorKey,
                  name: AppRoutes.webOrderWallet.name,
                  path: AppRoutes.webOrderWallet.webPath,
                  pageBuilder: (context, state) {
                    if (state.pathParameters.isEmpty) {
                      return FadeInRoute(
                        child: const NotFoundPage(
                          title: 'Pedido não encontrado',
                          message: 'O número do pedido não foi informado',
                        ),
                      );
                    }

                    final orderId = state.pathParameters['id'];

                    final activeOrder = getIt<RetrieveActiveOrder>()
                        .call(NoParams())
                        .getOrElse(() => null);

                    if (activeOrder == null && orderId != null) {
                      getIt<SaveActiveOrder>().call(
                        SaveActiveOrderParams(
                          activeOrder: ActiveOrder.now(
                            id: int.parse(orderId),
                            customerId: getIt<RetrieveCustomer>()
                                .call(NoParams())
                                .getOrElse(() => null)
                                ?.id,
                          ),
                        ),
                      );
                    }

                    if (!kIsWeb) {
                      return SlideInRoute(
                        child: OrderWalletPage(
                          orderId: int.parse(orderId!),
                        ),
                      );
                    }

                    return NoTransitionPage(
                      child: OrderWalletPage(
                        orderId: int.parse(orderId!),
                      ),
                    );
                  },
                ),
              ],
            ),
            GoRoute(
              parentNavigatorKey: shellNavigatorKey,
              name: AppRoutes.completedOrders.name,
              path: AppRoutes.completedOrders.webPath,
              pageBuilder: (context, state) {
                return const NoTransitionPage(
                  child: OrdersPage(type: OrdersPageType.completed),
                );
              },
              routes: [
                GoRoute(
                  parentNavigatorKey:
                      isMobileWeb ? rootNavigatorKey : shellNavigatorKey,
                  name: AppRoutes.completedOrderDetails.name,
                  path: ':id',
                  pageBuilder: (context, state) {
                    if (state.pathParameters.isEmpty) {
                      return NoTransitionPage(
                        child: placeholderPage(context),
                      );
                    }

                    final orderId = state.pathParameters['id'];

                    final clearancesLength =
                        state.uri.queryParameters['clearancesLength'] != null
                            ? int.parse(
                                state.uri.queryParameters['clearancesLength']!)
                            : 0;

                    if (MaterialTheme.getScreenSize(context) ==
                        ScreenSize.compact) {
                      return SlideInRoute(
                        child: OrderPage(
                          orderId: int.parse(orderId!),
                          clearancesLength: clearancesLength,
                        ),
                      );
                    }

                    return NoTransitionPage(
                      child: OrderPage(
                        orderId: int.parse(orderId!),
                        clearancesLength: clearancesLength,
                      ),
                    );
                  },
                ),
              ],
            ),
            GoRoute(
              parentNavigatorKey: shellNavigatorKey,
              name: AppRoutes.menu.name,
              path: AppRoutes.menu.webPath,
              pageBuilder: (context, state) => const NoTransitionPage(
                child: MenuPage(),
              ),
              routes: [
                GoRoute(
                  parentNavigatorKey:
                      isMobileWeb ? rootNavigatorKey : shellNavigatorKey,
                  name: AppRoutes.customerCreation.name,
                  path: AppRoutes.customerCreation.webPath,
                  pageBuilder: (context, state) => SlideInRoute(
                    child: const CustomerCreationPage(),
                  ),
                ),
                GoRoute(
                  parentNavigatorKey:
                      isMobileWeb ? rootNavigatorKey : shellNavigatorKey,
                  name: AppRoutes.profileWeb.name,
                  path: AppRoutes.profileWeb.path,
                  pageBuilder: (context, state) {
                    return FadeInRoute(
                      child: const ProfilePage(),
                    );
                  },
                  routes: [
                    GoRoute(
                      parentNavigatorKey:
                          isMobileWeb ? rootNavigatorKey : shellNavigatorKey,
                      name: AppRoutes.accountExclusionWeb.name,
                      path: AppRoutes.accountExclusionWeb.path,
                      pageBuilder: (context, state) {
                        return FadeInRoute(
                          child: const AccountExclusionPage(),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        )
      ],
    );
  }
}
