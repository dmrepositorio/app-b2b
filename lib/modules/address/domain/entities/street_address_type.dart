// Package imports:
import 'package:equatable/equatable.dart';

class StreetAddressType extends Equatable {
  final String value;
  final String description;

  const StreetAddressType({
    required this.value,
    required this.description,
  });

  @override
  List<Object?> get props => [value, description];
}
