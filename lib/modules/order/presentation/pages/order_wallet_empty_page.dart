// Flutter imports:
import 'package:app_jspecas/core/routes/app_router.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_circular_loading_indicator.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/routes/so_route_chrome.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_header/order_header_modal.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/search_result_list/search_result_list_not_found.dart';

class OrderWalletEmptyPage extends StatelessWidget {
  const OrderWalletEmptyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderWalletCubit>();
    final router = GoRouter.of(context);
    final spec = soChromeFor(name: AppRoutes.orderWalletEmpty.name);
    return BlocBuilder<OrderWalletCubit, OrderWalletState>(
      builder: (context, state) {
        return Stack(
          children: [
            Scaffold(
              backgroundColor: SoColor.background,
              appBar: MaterialTheme.getScreenSize(context) == ScreenSize.compact
                  ? SoHeader(
                      title: spec.title,
                      kind: spec.kind,
                      showBack: Navigator.canPop(context),
                    )
                  : null,
              body: SizedBox(
                width: double.infinity,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SearchResultListNotFound(
                      message: 'Nenhum pedido encontrado',
                    ),
                    const Gap(16),
                    IntrinsicWidth(
                      child: SoButton(
                        label: 'Criar novo pedido',
                        onPressed: () async {
                          await OrderHeaderModal.show(context);

                          if (cubit.activeOrder != null) {
                            while (router.canPop()) {
                              router.pop();
                            }
                            router.pushRoute(
                              AppRoutes.orderWallet,
                              pathParameters: {
                                'id': cubit.activeOrder!.id.toString(),
                              },
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            state is OrderWalletLoading && !state.isRefreshing
                ? Positioned.fill(
                    child: Container(
                      color: Colors.black.withOpacity(0.1),
                      child: const BaseCircularLoadingIndicator(),
                    ),
                  )
                : const SizedBox.shrink(),
          ],
        );
      },
    );
  }
}
