// Package imports:
import 'package:equatable/equatable.dart';

class Group extends Equatable {
  final String id;
  final String groupParentId;
  final String name;

  const Group({
    required this.id,
    required this.groupParentId,
    required this.name,
  });

  @override
  List<Object?> get props => [
        id,
        groupParentId,
        name,
      ];
}
