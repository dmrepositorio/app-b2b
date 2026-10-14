// Package imports:
import 'dart:convert';

import 'package:encrypt_shared_preferences/provider.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';

abstract class LocalClient {
  T? getValue<T>({required String key});

  Future<bool> setValue<T>({required String key, required T value});

  Future<bool> deleteValue({required String key});

  Future<T>? getAllValues<T>();
}

class LocalClientImpl implements LocalClient {
  final EncryptedSharedPreferences sharedPreferences;

  LocalClientImpl({required this.sharedPreferences});

  @override
  T? getValue<T>({required String key}) {
    try {
      return sharedPreferences.getString(key) as T?;
    } catch (e) {
      throw CacheException(
        title: 'Erro ao buscar dados localmente',
        message: e.toString(),
      );
    }
  }

  @override
  Future<bool> setValue<T>({required String key, required T value}) async {
    try {
      // if (value is bool) {
      //   return await sharedPreferences.setBool(key, value);
      // } else if (value is int) {
      //   return await sharedPreferences.setInt(key, value);
      // } else if (value is double) {
      //   return await sharedPreferences.setDouble(key, value);
      // } else if (value is String) {
      //   return await sharedPreferences.setString(key, value);
      // } else {
      //   return await sharedPreferences.setStringList(
      //       key, value as List<String>);
      // }
      return await sharedPreferences.setString(key, value as String);
      // catch (e) e não `on Exception`: a criptografia lança Error
      // (AssertionError/ArgumentError), que não é Exception e escaparia daqui,
      // deixando a UI presa em loading.
    } catch (e) {
      throw CacheException(
        title: 'Erro ao salvar dados localmente',
        message: e.toString(),
      );
    }
  }

  @override
  Future<bool> deleteValue({required String key}) async {
    try {
      return await sharedPreferences.remove(key);
    } catch (e) {
      throw CacheException(
        title: 'Erro ao remover dados localmente',
        message: e.toString(),
      );
    }
  }

  @override
  Future<T>? getAllValues<T>() async {
    try {
      final keys = await sharedPreferences.getKeys();

      final values = <String, dynamic>{};

      for (final key in keys) {
        try {
          values[key] = jsonDecode(sharedPreferences.getString(key) ?? '');
        } catch (e) {
          values[key] = {
            'error': e.toString(),
          };
        }
      }

      final prettyJson = const JsonEncoder.withIndent('  ').convert(values);

      return prettyJson as T;
    } on Exception catch (e) {
      throw CacheException(
        title: 'Erro ao buscar todos os dados localmente',
        message: e.toString(),
      );
    }
  }
}
