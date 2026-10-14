import 'package:equatable/equatable.dart';

class UserExistsStatus extends Equatable {
  final String message;

  const UserExistsStatus({
    required this.message,
  });

  @override
  List<Object?> get props => [message];
}
