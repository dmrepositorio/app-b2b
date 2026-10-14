// Package imports:
import 'package:equatable/equatable.dart';

class Origin extends Equatable {
  final num id;
  final String description;
  final bool active;

  const Origin({
    required this.id,
    required this.description,
    required this.active,
  });

  @override
  List<Object?> get props => [
        id,
        description,
        active,
      ];
}
