import 'package:app_jspecas/modules/auth/domain/entities/password_reset_result.dart';

class PasswordResetResultModel extends PasswordResetResult {
  const PasswordResetResultModel({
    required num userId,
    required String message,
  }) : super(
          userId: userId,
          message: message,
        );

  factory PasswordResetResultModel.fromJson({
    required Map<String, dynamic> json,
  }) {
    return PasswordResetResultModel(
      userId: json['usuario'],
      message: json['detalhes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'usuario': userId,
      'detalhes': message,
    };
  }
}
