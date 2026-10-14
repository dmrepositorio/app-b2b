import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/favorite/presentation/bloc/favorite_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FavoriteProviders {
  static final all = [
    BlocProvider<FavoriteCubit>(
      create: (context) => getIt<FavoriteCubit>(),
    ),
  ];
}
