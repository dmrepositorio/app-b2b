// Package imports:
import 'package:equatable/equatable.dart';

abstract class OrderBaseOption extends Equatable {
  final String? name;
  final String? value;

  const OrderBaseOption({
    this.name,
    this.value,
  });

  @override
  List<Object?> get props => [
        name,
        value,
      ];
}
