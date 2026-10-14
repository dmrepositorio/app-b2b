// Package imports:
import 'package:equatable/equatable.dart';

class Profile extends Equatable {
  final String? value;
  final String? description;

  const Profile({
    this.value,
    this.description,
  });

  bool get isB2B => value == 'E';

  @override
  List<Object?> get props => [
        value,
        description,
      ];
}
