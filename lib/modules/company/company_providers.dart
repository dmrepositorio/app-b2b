// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/company/presentation/bloc/company_selector_cubit.dart';

class CompanyProviders {
  static final all = [
    BlocProvider<CompanySelectorCubit>(
      create: (context) => getIt(),
    ),
  ];
}
