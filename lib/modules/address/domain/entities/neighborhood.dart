// Package imports:
import 'package:equatable/equatable.dart';

class Neighborhood extends Equatable {
  final num id;
  final String name;

  const Neighborhood({
    required this.id,
    required this.name,
  });

  const Neighborhood.empty()
      : id = 0,
        name = '';

  @override
  List<Object?> get props => [id, name];
}
