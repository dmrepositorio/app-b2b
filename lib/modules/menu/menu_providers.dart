// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';

class MenuProviders {
  static final all = [
    BlocProvider<MenuCubit>(
      create: (context) => getIt(),
    ),
  ];
}
