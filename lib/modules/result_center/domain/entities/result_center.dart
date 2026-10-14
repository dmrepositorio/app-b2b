// Package imports:
import 'package:equatable/equatable.dart';

class ResultCenter extends Equatable {
  final num? id;
  final num? parentId;
  final String? description;

  const ResultCenter({
    this.id,
    this.parentId,
    this.description,
  });

  @override
  List<Object?> get props => [
        id,
        parentId,
        description,
      ];
}
