// Package imports:
import 'package:app_jspecas/modules/product/presentation/bloc/products_carousel/products_carousel_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/product_details/product_details_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_cubit.dart';

class ProductProviders {
  static final all = [
    BlocProvider<SearchResultCubit>(
      create: (context) => getIt(),
    ),
    BlocProvider<ProductDetailsCubit>(
      create: (context) => getIt(),
    ),
    BlocProvider<ProductsCarouselCubit>(
      create: (context) => getIt(),
    ),
  ];
}
