import 'dart:convert';

import 'package:app_jspecas/modules/auth/data/models/user_model.dart';
import 'package:app_jspecas/modules/auth/domain/entities/auth_result.dart';
import 'package:app_jspecas/modules/auth/domain/entities/user.dart';

class AuthResultModel extends AuthResult {
  const AuthResultModel({
    required bool authorized,
    required (int?, User?) user,
    String? message,
    String? token,
  }) : super(
          authorized: authorized,
          user: user,
          message: message,
          token: token,
        );

  factory AuthResultModel.fromJson({required Map<String, dynamic> json}) {
    late final (int?, UserModel?) user;

    if (json['usuario'] != null) {
      json['usuario'] is num
          ? user = (json['usuario'], null)
          : user = (
              null,
              UserModel.fromJson(json: {
                'usuario': json['usuario'],
              }),
            );
    } else {
      user = (null, null);
    }

    return AuthResultModel(
      authorized: json['autorizado'],
      user: user,
      message: json['motivo'],
      token: json['token'],
    );
  }

  factory AuthResultModel.fromEntity(AuthResult entity) {
    return AuthResultModel(
      authorized: entity.authorized,
      user: entity.user,
      message: entity.message,
      token: entity.token,
    );
  }

  Map<String, dynamic> toJson() {
    final userId = user.$1;
    final userJson = user.$2 != null
        ? jsonEncode(UserModel.fromEntity(user: user.$2!))
        : null;

    return {
      'autorizado': authorized,
      'usuario': userId ?? userJson,
      'motivo': message,
    };
  }
}
