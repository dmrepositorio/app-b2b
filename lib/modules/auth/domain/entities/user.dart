// Package imports:
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/modules/auth/domain/entities/profile.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/result_center/domain/entities/result_center.dart';

class User extends Equatable {
  final num? id;
  final String? name;
  final String? fullName;
  final num? sellerId;
  final String? email;
  final String? password;
  final Company? company;
  final ResultCenter? resultCenter;
  final Profile? profile;
  final Customer? customer;

  /// O que o gestor liberou para esta conta no painel de admin.
  ///
  /// Chega no login e serve para a tela não oferecer o que a API vai recusar.
  /// Quem bloqueia de verdade é o servidor, com 403 — isto aqui é só para o
  /// vendedor não bater numa porta fechada.
  final List<String> permissions;

  const User({
    this.id,
    this.name,
    this.fullName,
    this.sellerId,
    this.email,
    this.password,
    this.company,
    this.resultCenter,
    this.profile,
    this.customer,
    this.permissions = const [],
  });

  bool can(String permission) => permissions.contains(permission);

  @override
  List<Object?> get props => [
        id,
        name,
        fullName,
        sellerId,
        email,
        password,
        company,
        resultCenter,
        profile,
        customer,
        permissions,
      ];
}
