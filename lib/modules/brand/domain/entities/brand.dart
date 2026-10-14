// Dart imports:

// Package imports:
import 'package:equatable/equatable.dart';

class Brand extends Equatable {
  final num? id;
  final String? description;
  final num? idProducer;
  final bool? isActive;

  const Brand({
    required this.id,
    required this.description,
    required this.idProducer,
    required this.isActive,
  });

  @override
  List<Object?> get props => [
        id,
        description,
        idProducer,
        isActive,
      ];
}
