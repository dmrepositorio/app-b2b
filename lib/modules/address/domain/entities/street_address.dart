// Package imports:
import 'package:equatable/equatable.dart';

class StreetAddress extends Equatable {
  final int id;
  final String? type;
  final String name;

  const StreetAddress({
    required this.id,
    required this.name,
    this.type,
  });

  const StreetAddress.empty()
      : type = '',
        id = 0,
        name = '';

  @override
  List<Object?> get props => [type, id, name];
}
