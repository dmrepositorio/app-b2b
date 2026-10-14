// Package imports:
import 'package:equatable/equatable.dart';

class Operation extends Equatable {
  final num id;
  final String description;
  final bool active;
  final String? date;

  const Operation({
    required this.id,
    required this.description,
    required this.active,
    required this.date,
  });

  @override
  List<Object?> get props => [
        id,
        description,
        active,
        date,
      ];
}
