import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/routes/so_route_chrome.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_button.dart';
import 'package:app_jspecas/modules/webview/presentation/bloc/web_view_cubit.dart';
import 'package:app_jspecas/modules/webview/presentation/bloc/web_view_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:go_router/go_router.dart';

class GenericWebViewPage extends StatelessWidget {
  final String? urlDestination;
  final bool showTopBar;
  const GenericWebViewPage(
      {super.key, required this.urlDestination, this.showTopBar = true});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WebViewCubit>();
    double progressLoading = 0;
    final spec = soChromeFor(name: AppRoutes.genericWebView.name);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        await cubit.canPop(context);
      },
      child: Scaffold(
        backgroundColor: SoColor.background,
        // Voltar passa pelo PopScope: volta no histórico do site antes de sair.
        appBar: showTopBar
            ? SoHeader(
                title: spec.title,
                kind: spec.kind,
                showBack: spec.showBack,
                actions: [
                  SoHeaderAction(
                    id: 'home',
                    icon: Icons.home_outlined,
                    label: 'Início',
                    onTap: () => context.go(AppRoutes.home.path),
                  ),
                  SoHeaderAction(
                    id: 'search',
                    icon: Icons.search_rounded,
                    label: 'Buscar produtos',
                    onTap: () => context.pushNamed(AppRoutes.search.name),
                  ),
                ],
                mark: const OrderWalletButton(),
              )
            : null,
        body: SafeArea(
          child: Stack(
            children: [
              InAppWebView(
                onProgressChanged: (controller, progress) {
                  progressLoading = cubit.progressChanged(progress / 100);
                },
                onWebViewCreated: (controller) {
                  cubit.webViewController = controller;
                },
                shouldOverrideUrlLoading: cubit.shouldOverrideUrlLoading,
                onCreateWindow: cubit.onCreateWindow,
                initialUrlRequest: URLRequest(
                  url: WebUri(urlDestination ?? ''),
                  allowsConstrainedNetworkAccess: true,
                ),
                onReceivedServerTrustAuthRequest:
                    (controller, challenge) async {
                  return ServerTrustAuthResponse(
                      action: ServerTrustAuthResponseAction.PROCEED);
                },
              ),
              BlocBuilder<WebViewCubit, WebViewState>(
                builder: (context, state) {
                  return progressLoading < 1.0 && state is! WebViewInitial
                      ? LinearProgressIndicator(
                          value: progressLoading,
                          backgroundColor: SoColor.primaryTint,
                          color: SoColor.primary,
                          minHeight: 6,
                        )
                      : const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
