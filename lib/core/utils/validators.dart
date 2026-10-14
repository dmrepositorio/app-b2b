import 'dart:developer';

import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:brasil_fields/brasil_fields.dart';

class Validators {
  static String? empty(String? value) {
    if (value == null || value.isEmpty) {
      return 'Campo obrigatório';
    }
    return null;
  }

  static String? password(
    String? value, {
    String? previousPassword,
    required int minLength,
  }) {
    if (value == null || value.isEmpty) {
      return 'Campo obrigatório';
    }

    if (previousPassword != null && value != previousPassword) {
      return 'As senhas não coincidem';
    }

    if (value.length < minLength) {
      return 'Senha deve ter no mínimo $minLength caracteres';
    }

    return null;
  }

  static String? cnpj(String? value) {
    if (value == null || value.isEmpty) {
      return 'Campo obrigatório';
    }

    final sanitizedValue = Helpers.sanitizeDocument(value);

    log('CNPJ: $sanitizedValue');

    if (!UtilBrasilFields.isCNPJValido(sanitizedValue)) {
      return 'CNPJ inválido';
    }

    return null;
  }
}
