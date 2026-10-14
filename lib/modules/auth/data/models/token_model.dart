import 'package:app_jspecas/modules/auth/domain/entities/token.dart';

class TokenModel extends Token {
  const TokenModel({
    required String accessToken,
  }) : super(
          accessToken: accessToken,
        );

  factory TokenModel.fromJson({required Map<String, dynamic> json}) {
    return TokenModel(
      accessToken: json['token'],
    );
  }

  factory TokenModel.fromEntity({required Token token}) {
    return TokenModel(
      accessToken: token.accessToken,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': accessToken,
    };
  }
}
