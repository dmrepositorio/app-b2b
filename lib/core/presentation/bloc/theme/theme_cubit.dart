import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/presentation/bloc/theme/theme_state.dart';
import 'package:app_jspecas/modules/user/data/models/user_preferences_model.dart';
import 'package:app_jspecas/modules/user/domain/entities/user_preferences.dart';
import 'package:app_jspecas/modules/user/domain/usecases/retrieve_user_preferences.dart';
import 'package:app_jspecas/modules/user/domain/usecases/update_user_preferences.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ThemeCubit extends Cubit<ThemeState> {
  late final UpdateUserPreferences _updateUserPreferences;
  late final RetrieveUserPreferences _retrieveUserPreferences;

  ThemeCubit({
    required UpdateUserPreferences updateUserPreferences,
    required RetrieveUserPreferences retrieveUserPreferences,
  }) : super(LightTheme()) {
    _updateUserPreferences = updateUserPreferences;
    _retrieveUserPreferences = retrieveUserPreferences;
  }

  UserPreferences get userPreferences => _retrieveUserPreferences(NoParams())
      .getOrElse(() => UserPreferences.newUserPreferences());

  void toggleTheme() {
    final UserPreferences newUserPreferences =
        UserPreferencesModel.fromEntity(userPreferences: userPreferences)
            .copyWith(
      isDarkMode: !userPreferences.isDarkMode,
    );
    _updateUserPreferences(
        UpdateUserPreferencesParams(userPreferences: newUserPreferences));
    emit(newUserPreferences.isDarkMode ? DarkTheme() : LightTheme());
  }
}
