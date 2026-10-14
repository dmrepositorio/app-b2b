import 'package:equatable/equatable.dart';

enum UserType {
  b2b,
  seller,
}

extension UserTypeExtension on UserType {
  String get value {
    switch (this) {
      case UserType.b2b:
        return 'b2b';
      case UserType.seller:
        return 'seller';
    }
  }
}

class UserPreferences extends Equatable {
  final UserType userType;
  final bool isCreatingAccount;
  final bool isDarkMode;

  const UserPreferences({
    this.userType = UserType.b2b,
    this.isCreatingAccount = false,
    this.isDarkMode = false,
  });

  factory UserPreferences.newUserPreferences() {
    return const UserPreferences(
      userType: UserType.b2b,
      isCreatingAccount: false,
      isDarkMode: false,
    );
  }

  @override
  List<Object?> get props => [userType, isCreatingAccount, isDarkMode];
}
