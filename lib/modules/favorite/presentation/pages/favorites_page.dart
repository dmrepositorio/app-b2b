import 'dart:developer';

import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/modules/favorite/presentation/bloc/favorite_cubit.dart';
import 'package:app_jspecas/modules/favorite/presentation/bloc/favorite_state.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_card/product_card.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:jslabs_theme/themes/theme.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  late final FavoriteCubit cubit;

  @override
  void initState() {
    cubit = context.read<FavoriteCubit>();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    cubit.fetchRemoteFavorites();

    return Scaffold(
      backgroundColor: SoColor.background,
      body: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 22,
        ),
        child: SingleChildScrollView(
          child: BlocConsumer<FavoriteCubit, FavoriteState>(
            listener: (context, state) {},
            builder: (context, state) {
              log('FavoritesPage: ${state.runtimeType}');

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Gap(22),
                  if (state is FavoriteLoaded) ...[
                    const Text(
                      'Favoritos',
                      style: TextStyle(
                        color: SoColor.ink,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -.3,
                      ),
                    ),
                    const Gap(22)
                  ],
                  if (state is FavoriteLoading)
                    SizedBox(
                      height: MediaQuery.of(context).size.height / 1.5,
                      width: double.infinity,
                      child: const Center(
                        child:
                            CircularProgressIndicator(color: SoColor.primary),
                      ),
                    ),
                  if (state is FavoriteError) ...[
                    SoNotice(
                      icon: Icons.error_outline_rounded,
                      text: state.message,
                    ),
                    const Gap(16),
                    SoButton(
                      label: 'Tentar de novo',
                      variant: SoButtonVariant.secondary,
                      onPressed: () => cubit.fetchRemoteFavorites(),
                    ),
                  ],
                  if (state is FavoriteEmpty)
                    SizedBox(
                      height: MediaQuery.of(context).size.height / 1.5,
                      width: double.infinity,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SoIconBubble(Icons.heart_broken, size: 72),
                          const Gap(22),
                          const Text(
                            'Nenhum produto favorito encontrado',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: SoColor.ink,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Gap(22),
                          SoButton(
                            label: 'Buscar Produtos',
                            icon: Icons.search,
                            onPressed: () {
                              if (MaterialTheme.getScreenSize(context) !=
                                  ScreenSize.compact) {
                                final searchBarCubit = getIt<SearchBarCubit>();
                                searchBarCubit.webSearchBarFocusNode
                                    .requestFocus();
                                return;
                              }
                              context.pushNamed(AppRoutes.search.name);
                            },
                          ),
                        ],
                      ),
                    ),
                  if (state is FavoriteLoaded)
                    SizedBox(
                      width: double.infinity,
                      child: ProductList(
                        products: state.products,
                        itemCount: state.products.length,
                        forceProductLoad: true,
                        productCardSize: MediaQuery.sizeOf(context).width > 1632
                            ? ProductCardSize.small
                            : ProductCardSize.medium,
                        mainAxisExtent:
                            MediaQuery.sizeOf(context).width > 1632 ? 250 : 415,
                        minCount:
                            MediaQuery.sizeOf(context).width > 1632 ? 4 : 5,
                      ),
                    ),
                  const Gap(22),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
