import 'package:equatable/equatable.dart';

class UserFilter extends Equatable {
  final String? id;
  final String? name;
  final String? email;

  const UserFilter({
    this.id,
    this.name,
    this.email,
  });

  @override
  List<Object?> get props => [];
}
