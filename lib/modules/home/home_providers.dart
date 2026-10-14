// Package imports:
import 'package:app_jspecas/modules/home/modules/content/presentation/bloc/home_content_cubit.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/bloc/pagination_carousel/pagination_carousel_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/home/presentation/bloc/home_cubit.dart';

class HomeProviders {
  static final all = [
    BlocProvider<HomeCubit>(
      create: (context) => getIt(),
    ),
    BlocProvider<HomeContentCubit>(
      create: (context) => getIt(),
    ),
    BlocProvider<PaginationCarouselCubit>(
      create: (context) => getIt(),
    ),
  ];
}
