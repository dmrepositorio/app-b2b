import 'package:app_jspecas/core/firebase/domain/entities/user_filter.dart';

class UserFilterModel extends UserFilter {
  const UserFilterModel({
    String? id,
    String? name,
    String? email,
  }) : super(
          id: id,
          name: name,
          email: email,
        );

  factory UserFilterModel.fromJson(Map<String, dynamic> json) {
    return UserFilterModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
    };
  }
}
