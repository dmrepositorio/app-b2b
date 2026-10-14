// Package imports:
import 'package:equatable/equatable.dart';

class Region extends Equatable {
  final String? id;
  final String? name;
  final bool active;
  final String? pricingTableId;

  const Region({
    this.id,
    this.name,
    required this.active,
    this.pricingTableId,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        active,
        pricingTableId,
      ];
}
