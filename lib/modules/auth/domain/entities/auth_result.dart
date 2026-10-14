import 'package:app_jspecas/modules/auth/domain/entities/user.dart';
import 'package:equatable/equatable.dart';

class AuthResult extends Equatable {
  final bool authorized;
  final (int?, User?) user;
  final String? message;

  /// Token da sessão devolvido pelo login.
  ///
  /// A API exige `Authorization: Bearer` nas rotas de catálogo, pedidos,
  /// clientes, agenda e check-in — sem guardar isto aqui, tudo responde 401.
  final String? token;

  const AuthResult({
    required this.authorized,
    required this.user,
    this.message,
    this.token,
  });

  @override
  List<Object?> get props => [authorized, user, message, token];
}
