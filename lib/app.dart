// Flutter imports:
import 'package:app_jspecas/core/config/marca.dart';
import 'package:app_jspecas/core/checkout/checkout_dependecy_injection.dart';
import 'package:app_jspecas/core/messenger/messenger_providers.dart';
import 'package:app_jspecas/core/presentation/bloc/theme/theme_cubit.dart';
import 'package:app_jspecas/core/presentation/bloc/theme/theme_state.dart';
import 'package:app_jspecas/core/presentation/widgets/app_splash.dart';
import 'package:app_jspecas/core/sentry_log/sentry_logs_providers.dart';
import 'package:app_jspecas/modules/brand/brand_providers.dart';
import 'package:app_jspecas/modules/favorite/favorite_providers.dart';
import 'package:app_jspecas/modules/seller/seller_providers.dart';
import 'package:app_jspecas/modules/vehicle/vehicle_providers.dart';
import 'package:app_jspecas/modules/webview/webview_providers.dart';
import 'package:flutter/gestures.dart';
import 'package:app_jspecas/modules/user/user_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:app_jspecas/core/atualizacao/atualizacao_gate.dart';
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/core_providers.dart';
import 'package:app_jspecas/core/firebase/firebase_providers.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/modules/address/address_providers.dart';
import 'package:app_jspecas/modules/auth/auth_providers.dart';
import 'package:app_jspecas/modules/category/category_providers.dart';
import 'package:app_jspecas/modules/clearance/clearance_providers.dart';
import 'package:app_jspecas/modules/company/company_providers.dart';
import 'package:app_jspecas/modules/customer/customer_providers.dart';
import 'package:app_jspecas/modules/group/group_providers.dart';
import 'package:app_jspecas/modules/home/home_providers.dart';
import 'package:app_jspecas/modules/menu/menu_providers.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/negotiation_providers.dart';
import 'package:app_jspecas/modules/order/modules/operation/operation_providers.dart';
import 'package:app_jspecas/modules/order/modules/origin/origin_providers.dart';
import 'package:app_jspecas/modules/order/modules/output_type/output_type_providers.dart';
import 'package:app_jspecas/modules/order/order_providers.dart';
import 'package:app_jspecas/modules/product/product_providers.dart';
import 'package:app_jspecas/modules/region/region_providers.dart';
import 'package:app_jspecas/modules/shipping/shipping_providers.dart';
import 'package:jslabs_theme/themes/util.dart';

enum AppFlavor {
  development,
  staging,
  production,
}

//Mouseclick not work in singleChieldScrollView on web: https://docs.flutter.dev/release/breaking-changes/default-scroll-behavior-drag
class CustomScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
      };
}

// ignore: must_be_immutable
class App extends StatelessWidget {
  final AppFlavor flavor;

  const App({
    super.key,
    required this.flavor,
  });
  // final _router = getIt<GoRouter>();

  @override
  Widget build(BuildContext context) {
    //router must be inside build method for hot reload to work
    // if (kIsWeb && router == null) {
    //   router = AppRouter.getRouter(context: context);
    // }
    TextTheme textTheme = createTextTheme(context);
    MaterialTheme theme = MaterialTheme(textTheme);
    return MultiBlocProvider(
      providers: [
        ...CoreProviders.all,
        ...FirebaseProviders.all,
        ...SentryLogsProviders.all,
        ...AuthProviders.all,
        ...UserProviders.all,
        ...CustomerProviders.all,
        ...ShippingProviders.all,
        ...RegionProviders.all,
        ...ProductProviders.all,
        ...FavoriteProviders.all,
        ...CompanyProviders.all,
        ...OperationProviders.all,
        ...OriginProviders.all,
        ...NegotiationProviders.all,
        ...OutputTypeProviders.all,
        ...OrderProviders.all,
        ...ClearanceProviders.all,
        ...GroupProviders.all,
        ...CategoryProviders.all,
        ...BrandProviders.all,
        ...HomeProviders.all,
        ...MenuProviders.all,
        ...AddressProviders.all,
        ...WebviewProviders.all,
        ...MessengerProviders.all,
        ...VehicleProviders.all,
        ...SellerProviders.all,
        ...CheckoutDependecyInjection.getProvidersCheckout(),
      ],
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: kIsWeb ? MaterialTheme.getTextScaler(context) : null,
        ),
        child: BlocBuilder<ThemeCubit, ThemeState>(builder: (context, state) {
          return MaterialApp.router(
              scrollBehavior: CustomScrollBehavior(),
              title: 'Força de Vendas | ${Marca.nomeCompleto}',
              routerConfig: getIt<GoRouter>(),
              builder: (context, child) =>
                  AtualizacaoGate(child: child ?? const SizedBox.shrink()),
              debugShowCheckedModeBanner: false,
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              theme: state is DarkTheme
                  ? theme.dark().copyWith(
                        scaffoldBackgroundColor:
                            theme.dark().colorScheme.surfaceDim,
                        bottomSheetTheme: BottomSheetThemeData(
                          backgroundColor: theme.dark().colorScheme.surface,
                          surfaceTintColor: theme.dark().colorScheme.surface,
                          dragHandleColor: theme.dark().colorScheme.outline,
                        ),
                      )
                  : theme.light().copyWith(
                        colorScheme: theme.light().colorScheme.copyWith(
                          primary: soLightTheme().colorScheme.primary,
                          onPrimary: soLightTheme().colorScheme.onPrimary,
                        ),
                        // Fonte e campos do design valem para o app todo,
                        // não só para as telas redesenhadas.
                        textTheme: theme
                            .light()
                            .textTheme
                            .apply(fontFamily: soFontFamily),
                        primaryTextTheme: theme
                            .light()
                            .primaryTextTheme
                            .apply(fontFamily: soFontFamily),
                        inputDecorationTheme:
                            soLightTheme().inputDecorationTheme,
                        scaffoldBackgroundColor: SoColor.background,
                        bottomSheetTheme: BottomSheetThemeData(
                          backgroundColor: theme.light().colorScheme.surface,
                          surfaceTintColor: theme.light().colorScheme.surface,
                          dragHandleColor: theme.light().colorScheme.outline,
                        ),
                      )
              // theme: ThemeData(
              //   colorScheme: const ColorScheme.light(
              //     primary: Theme.of(context).colorScheme.primary,
              //     onPrimary: Theme.of(context).colorScheme.surface,
              //     surface: Theme.of(context).colorScheme.surface,
              //     surfaceTint: Theme.of(context).colorScheme.surface,
              //   ),
              //   bottomSheetTheme: const BottomSheetThemeData(
              //     backgroundColor: Theme.of(context).colorScheme.surface,
              //     surfaceTintColor: Theme.of(context).colorScheme.surface,
              //     dragHandleColor: Theme.of(context).colorScheme.secondaryContainer,
              //   ),
              //   textSelectionTheme: TextSelectionThemeData(
              //     cursorColor: Theme.of(context).colorScheme.primary,
              //     selectionColor: Theme.of(context).colorScheme.primary.withOpacity(0.5),
              //     selectionHandleColor: Theme.of(context).colorScheme.primary,
              //   ),
              // ),
              );
        }),
      ),
    );
  }
}

/// Primeiro frame é o splash. Firebase e o DI rodam por baixo.
/// O splash do sistema só sai no primeiro frame; se o boot esperar a rede,
/// a tela fica no ícone do launcher e o MP4 nunca começa.
class AppBoot extends StatefulWidget {
  const AppBoot({
    super.key,
    required this.flavor,
    required this.boot,
  });

  final AppFlavor flavor;
  final Future<void> Function() boot;

  @override
  State<AppBoot> createState() => _AppBootState();
}

class _AppBootState extends State<AppBoot> {
  var _ready = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.boot().then((_) {
        if (mounted) setState(() => _ready = true);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppSplashGate(
      child: _ready
          ? App(flavor: widget.flavor)
          : const ColoredBox(color: Colors.white),
    );
  }
}
