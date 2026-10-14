// Package imports:
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/group/domain/entities/group.dart';

abstract class GroupSectionState extends Equatable {
  const GroupSectionState();

  @override
  List<Object> get props => [];
}

class GroupSectionInitial extends GroupSectionState {}

class GroupSectionLoading extends GroupSectionState {}

class GroupSectionLoaded extends GroupSectionState {
  final List<Group> groups;

  const GroupSectionLoaded({
    required this.groups,
  });
}

class GroupSectionError extends GroupSectionState implements BaseStateError {
  @override
  final String title;

  @override
  final String message;

  const GroupSectionError({
    required this.title,
    required this.message,
  });
}
