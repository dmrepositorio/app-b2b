import 'package:flutter/material.dart';

/// Cores do design do app (Social App Redesign, padrão do site B2B): escuro
/// + laranja, cards brancos, botões pill. Fonte única de cor do app — antes
/// vinha do pacote so_ui, que só existia na máquina de quem o criou.
abstract final class SoColor {
  // Outra empresa troca estas cores na geração, com `--dart-define`.
  static const primary =
      Color(int.fromEnvironment('COR_PRIMARIA', defaultValue: 0xFFF26A1B));
  static const primaryHover = Color(
      int.fromEnvironment('COR_PRIMARIA_ESCURA', defaultValue: 0xFFD55A12));
  static const primaryTint = Color(
      int.fromEnvironment('COR_PRIMARIA_FUNDO', defaultValue: 0xFFFDE8DA));
  static const primarySoft = Color(
      int.fromEnvironment('COR_PRIMARIA_SUAVE', defaultValue: 0xFFF7B894));
  static const onPrimary = Color(0xFFFFFFFF);

  static const ink = Color(0xFF15171D);
  static const inkSoft = Color(0xFF4B5563);
  static const muted = Color(0xFF6B7280);
  static const neutral400 = Color(0xFF9CA3AF);
  static const neutral300 = Color(0xFFD1D5DB);
  static const border = Color(0xFFE6E7EA);
  static const offWhite = Color(0xFFF1F1F3);
  static const background = Color(0xFFF5F5F6);
  static const card = Color(0xFFFFFFFF);

  static const danger = Color(0xFFD62828);
  static const warning = Color(0xFFB45309);
  static const warningTint = Color(0xFFFDE8DA);
  static const success = Color(0xFF0F8A4D);

  /// Topo escuro das telas principais e fundo do login.
  static const dark =
      Color(int.fromEnvironment('COR_ESCURA', defaultValue: 0xFF15171D));
  static const loginBg = dark;
  static const loginSurface = card;
  static const scrim = Color(0x9E15171D);
}

abstract final class SoRadius {
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 18.0;
  static const sheet = 28.0;
  static const pill = 999.0;
}
