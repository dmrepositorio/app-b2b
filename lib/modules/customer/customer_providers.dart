// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_cubit.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_selector/customer_selector_cubit.dart';

class CustomerProviders {
  static final all = [
    BlocProvider<CustomerSelectorCubit>(
      create: (context) => getIt(),
    ),
    BlocProvider<CustomerCreatorCubit>(
      create: (context) => getIt(),
    ),
  ];
}
