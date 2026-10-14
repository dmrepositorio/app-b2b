// Package imports:
import 'package:app_jspecas/modules/auth/presentation/bloc/sign_up/sign_up_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/auth/presentation/bloc/sign_in_cubit.dart';

class AuthProviders {
  static final all = [
    BlocProvider<SignInCubit>(
      create: (context) => getIt<SignInCubit>(),
    ),
    BlocProvider<SignUpCubit>(
      create: (context) => getIt<SignUpCubit>(),
    ),
  ];
}
