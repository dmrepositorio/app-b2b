// Dart imports:
import 'dart:developer';

// Package imports:
import 'package:bloc/bloc.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/group/domain/entities/group.dart';
import 'package:app_jspecas/modules/group/domain/usecases/get_groups.dart';
import 'package:app_jspecas/modules/group/presentation/bloc/group_section/group_section_states.dart';

class GroupSectionCubit extends Cubit<GroupSectionState> {
  late final GetGroups _getGroups;

  final List<Group> _groups = [];

  GroupSectionCubit({
    required GetGroups getGroups,
  }) : super(GroupSectionInitial()) {
    _getGroups = getGroups;
  }
  List<Group> get groups => _groups;

  void resetState() {
    emit(GroupSectionInitial());
  }

  Future<void> getGroupsList() async {
    log('Called getGroupsList');

    emit(GroupSectionLoading());

    final result = await _getGroups(NoParams());

    result.fold((failure) {
      emit(
        GroupSectionError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
        ),
      );
    }, (groups) {
      _groups.clear();
      _groups.addAll(groups);

      emit(
        GroupSectionLoaded(
          groups: groups,
        ),
      );
    });
  }
}
