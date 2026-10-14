// Project imports:
import 'package:app_jspecas/core/config/domain/entities/base_config.dart';

class BaseConfigModel extends BaseConfig {
  const BaseConfigModel({
    required bool isFirstAccess,
  }) : super(
          isFirstAccess: isFirstAccess,
        );

  factory BaseConfigModel.fromJson({required Map<String, dynamic> json}) {
    return BaseConfigModel(
      isFirstAccess: json['isFirstAccess'],
    );
  }

  factory BaseConfigModel.fromEntity({required BaseConfig baseConfig}) {
    return BaseConfigModel(
      isFirstAccess: baseConfig.isFirstAccess,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isFirstAccess': isFirstAccess,
    };
  }

  BaseConfigModel copyWith({
    bool? isFirstAccess,
  }) {
    return BaseConfigModel(
      isFirstAccess: isFirstAccess ?? this.isFirstAccess,
    );
  }
}
