// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/region/presentation/bloc/region_selector/region_selector_cubit.dart';

class RegionProviders {
  static final all = [
    BlocProvider<RegionSelectorCubit>(
      create: (context) => getIt(),
    ),
  ];
}
