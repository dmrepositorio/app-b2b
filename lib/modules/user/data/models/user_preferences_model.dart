import 'package:app_jspecas/modules/user/domain/entities/user_preferences.dart';

class UserPreferencesModel extends UserPreferences {
  const UserPreferencesModel({
    UserType userType = UserType.b2b,
    bool isCreatingAccount = false,
    bool isDarkMode = false,
  }) : super(
          userType: userType,
          isCreatingAccount: isCreatingAccount,
          isDarkMode: isDarkMode,
        );

  factory UserPreferencesModel.fromJson({required Map<String, dynamic> json}) {
    return UserPreferencesModel(
      userType: UserType.values.firstWhere(
        (element) => element.index == json['userType'],
      ),
      isCreatingAccount: json['isCreatingAccount'],
      isDarkMode: json['isDarkMode'] ?? false,
    );
  }

  factory UserPreferencesModel.fromEntity(
      {required UserPreferences userPreferences}) {
    return UserPreferencesModel(
      userType: userPreferences.userType,
      isCreatingAccount: userPreferences.isCreatingAccount,
      isDarkMode: userPreferences.isDarkMode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userType': userType.index,
      'isCreatingAccount': isCreatingAccount,
      'isDarkMode': isDarkMode,
    };
  }

  UserPreferencesModel copyWith({
    UserType? userType,
    bool? isCreatingAccount,
    bool? isDarkMode,
  }) {
    return UserPreferencesModel(
      userType: userType ?? this.userType,
      isCreatingAccount: isCreatingAccount ?? this.isCreatingAccount,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }
}
