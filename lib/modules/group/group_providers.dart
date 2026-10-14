// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/group/presentation/bloc/group_section/group_section_cubit.dart';

class GroupProviders {
  static final all = [
    BlocProvider<GroupSectionCubit>(
      create: (context) => getIt(),
    )
  ];
}
