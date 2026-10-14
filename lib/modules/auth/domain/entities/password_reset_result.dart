import 'package:equatable/equatable.dart';

class PasswordResetResult extends Equatable {
  final num userId;
  final String message;

  const PasswordResetResult({
    required this.userId,
    required this.message,
  });

  @override
  List<Object?> get props => [userId, message];
}
