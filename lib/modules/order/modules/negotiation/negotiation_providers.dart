import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/presentation/bloc/negotiation_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NegotiationProviders {
  static final all = [
    BlocProvider<NegotiationCubit>(
      create: (context) => getIt(),
    ),
  ];
}
