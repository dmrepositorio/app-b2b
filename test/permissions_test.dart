// Permissões: do login até o cache local.
//
// O caminho todo é silencioso quando quebra — uma chave errada não dá erro,
// só devolve lista vazia, e aí o vendedor abre o app com a tela sem nenhum
// atalho. Por isso o teste usa o corpo real que a API devolve.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:app_jspecas/modules/auth/data/models/auth_result_model.dart';
import 'package:app_jspecas/modules/auth/data/models/user_model.dart';

/// Resposta real de POST /api/gateway/login?type=seller (o `data` do wrapper),
/// com gilliard.dev. Só o e-mail foi trocado.
const _loginReal = {
  'autorizado': true,
  'token': 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.payload.assinatura',
  'usuario': {
    'codusu': 129,
    'nomeusu': 'GILLIARD.DEV',
    'nomeusucplt': 'Gilliard Damaceno',
    'email': 'vendedor@exemplo.com.br',
    'codvend': 49,
    'perfil': {'perfil_desc': 'Vendedor', 'perfil_valor': 'V'},
    'empresa': {
      'codemp': 1,
      'codtabcalc': 0,
      'cgc': '01784496000102',
      'nomefantasia': 'SOCIAL DISTRIBUIDORA',
      'razaosocial': 'SOCIAL DISTRIBUIDORA LTDA',
    },
    'centrocusto': {
      'codcencus': 0,
      'codcencuspai': 0,
      'descrcencus': '<SEM CENTRO DE RESULTADO>',
    },
    'customer': null,
    'perfil_acesso': 'vendedor',
    'permissoes': [
      'catalogo.ver',
      'clientes.ver',
      'clientes.editar',
      'pedidos.ver',
      'pedidos.criar',
      'agenda.ver',
      'agenda.editar',
      'checkin.ver',
      'checkin.registrar',
      'cadastro_visita.ver',
      'cadastro_visita.criar',
      'dashboard.ver',
      'negociacoes.ver',
    ],
  },
};

void main() {
  group('login', () {
    test('le o token que a API devolve', () {
      final resultado = AuthResultModel.fromJson(
        json: Map<String, dynamic>.from(_loginReal),
      );

      expect(resultado.authorized, isTrue);
      expect(resultado.token, isNotNull);
      expect(resultado.token, startsWith('eyJ'));
    });

    test('le as 13 permissoes do vendedor', () {
      final resultado = AuthResultModel.fromJson(
        json: Map<String, dynamic>.from(_loginReal),
      );

      final user = resultado.user.$2!;

      expect(user.permissions, hasLength(13));
      expect(user.can('checkin.registrar'), isTrue);
      expect(user.can('cadastro_visita.ver'), isTrue);
      // Permissão de painel não é de vendedor.
      expect(user.can('admin.usuarios.gerenciar'), isFalse);
    });

    test('login sem o campo nao explode, so vem sem permissao', () {
      final semCampo = jsonDecode(jsonEncode(_loginReal)) as Map<String, dynamic>;
      (semCampo['usuario'] as Map).remove('permissoes');
      (semCampo as Map).remove('token');

      final resultado = AuthResultModel.fromJson(json: semCampo);

      expect(resultado.token, isNull);
      expect(resultado.user.$2!.permissions, isEmpty);
    });
  });

  group('cache local', () {
    test('permissoes sobrevivem ao toJson/fromJson do usuario salvo', () {
      final original = AuthResultModel.fromJson(
        json: Map<String, dynamic>.from(_loginReal),
      ).user.$2!;

      // É exatamente o que o LocalAuthDatasource faz para guardar e reler.
      final salvo = jsonEncode(UserModel.fromEntity(user: original).toJson());
      final relido = UserModel.fromJson(json: jsonDecode(salvo));

      expect(relido.permissions, equals(original.permissions));
      expect(relido.can('pedidos.criar'), isTrue);
      expect(relido.sellerId, 49);
    });
  });
}
