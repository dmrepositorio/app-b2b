// Project imports:
import 'package:app_jspecas/modules/auth/domain/entities/profile.dart';

class ProfileModel extends Profile {
  const ProfileModel({
    String? value,
    String? description,
  }) : super(
          value: value,
          description: description,
        );

  factory ProfileModel.fromJson({required Map<String, dynamic> json}) {
    return ProfileModel(
      value: json['perfil_valor'],
      description: json['perfil_desc'],
    );
  }

  factory ProfileModel.fromEntity({required Profile profile}) {
    return ProfileModel(
      value: profile.value,
      description: profile.description,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'perfil_valor': value,
      'perfil_desc': description,
    };
  }
}
