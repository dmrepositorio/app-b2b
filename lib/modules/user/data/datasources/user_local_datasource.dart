import 'dart:convert';

import 'package:app_jspecas/core/data/datasources/local_client.dart';
import 'package:app_jspecas/modules/user/data/models/user_preferences_model.dart';

abstract interface class UserLocalDataSource {
  UserPreferencesModel? retrieveUserPreferences();
  Future<bool> updateUserPreferences({
    required UserPreferencesModel userPreferences,
  });
  Future<bool> deleteUserPreferences();
}

class UserLocalDataSourceImpl implements UserLocalDataSource {
  final LocalClient localClient;

  UserLocalDataSourceImpl({
    required this.localClient,
  });

  final String _userPreferencesKey = 'CACHED_USER_PREFERENCES';
  @override
  UserPreferencesModel? retrieveUserPreferences() {
    final userPreferencesJson =
        localClient.getValue<String>(key: _userPreferencesKey);
    if (userPreferencesJson != null) {
      return UserPreferencesModel.fromJson(
          json: jsonDecode(userPreferencesJson));
    }
    return null;
  }

  @override
  Future<bool> updateUserPreferences({
    required UserPreferencesModel userPreferences,
  }) async {
    final userPreferencesJson = jsonEncode(userPreferences.toJson());
    return localClient.setValue<String>(
      key: _userPreferencesKey,
      value: userPreferencesJson,
    );
  }

  @override
  Future<bool> deleteUserPreferences() async {
    return localClient.deleteValue(key: _userPreferencesKey);
  }
}
