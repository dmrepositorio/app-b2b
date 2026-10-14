import 'package:equatable/equatable.dart';

class Category extends Equatable {
  final int id;
  final int parentId;
  final String description;

  const Category({
    required this.id,
    required this.parentId,
    required this.description,
  });

  @override
  List<Object?> get props => [id, parentId, description];
}
