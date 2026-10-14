// Package imports:
import 'package:app_jspecas/core/presentation/bloc/theme/theme_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';

class CoreProviders {
  static final all = [
    BlocProvider<SearchBarCubit>(
      create: (context) => getIt(),
    ),
    BlocProvider<ThemeCubit>(
      create: (context) => getIt(),
    ),
  ];
}
