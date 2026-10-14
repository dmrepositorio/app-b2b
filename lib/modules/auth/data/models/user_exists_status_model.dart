import 'package:app_jspecas/modules/auth/domain/entities/user_exists_status.dart';

class UserExistsStatusModel extends UserExistsStatus {
  const UserExistsStatusModel({
    required String message,
  }) : super(
          message: message,
        );

  factory UserExistsStatusModel.fromJson({required Map<String, dynamic> json}) {
    return UserExistsStatusModel(
      message: json['detalhes'],
    );
  }

  factory UserExistsStatusModel.fromEntity(
      {required UserExistsStatus userExistsStatus}) {
    return UserExistsStatusModel(
      message: userExistsStatus.message,
    );
  }
}
