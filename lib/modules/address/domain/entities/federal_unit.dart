// Package imports:
import 'package:equatable/equatable.dart';

class FederalUnit extends Equatable {
  final num id;
  final String name;
  final String initials;

  const FederalUnit({
    required this.id,
    required this.name,
    required this.initials,
  });

  const FederalUnit.empty()
      : id = 0,
        name = '',
        initials = '';

  @override
  List<Object?> get props => [id, name, initials];
}
