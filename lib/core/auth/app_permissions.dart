// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';

/// Chaves de permissão, iguais às do catálogo da API
/// (`src/modules/admin/permissions.catalog.ts`).
///
/// Só as que a tela usa para decidir o que mostrar. Errar uma chave aqui não
/// quebra nada visivelmente — o item some para todo mundo —, então quando
/// mexer numa, confira o nome contra o catálogo da API.
class AppPermissions {
  static const catalogoVer = 'catalogo.ver';
  static const clientesVer = 'clientes.ver';
  static const clientesEditar = 'clientes.editar';
  static const pedidosVer = 'pedidos.ver';
  static const agendaVer = 'agenda.ver';
  static const checkinRegistrar = 'checkin.registrar';
  static const cadastroVisitaVer = 'cadastro_visita.ver';
  static const dashboardVer = 'dashboard.ver';
  static const orcamentoAgenteUsar = 'orcamento.agente.usar';
}

/// Se a conta logada tem a permissão.
///
/// Conta sem nenhuma permissão salva (sessão criada antes desta versão)
/// responde `false` para tudo, e a tela ficaria vazia. Por isso o login exige
/// token novo: quem atualiza o app passa pelo login uma vez e volta com a
/// lista preenchida.
bool userCan(String permission) {
  // Sem MenuCubit registrado não há sessão para consultar. Responder `false`
  // esconde o atalho em vez de estourar no meio do build — e esconder é o
  // lado seguro: a API recusaria a chamada de qualquer forma.
  if (!getIt.isRegistered<MenuCubit>()) return false;

  return getIt<MenuCubit>().user?.can(permission) ?? false;
}
