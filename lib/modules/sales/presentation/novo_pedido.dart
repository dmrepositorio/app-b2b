import 'package:flutter/material.dart';

import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/sales/data/datasources/draft_local_datasource.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/draft_order_page.dart';

bool _criando = false;

/// Abre um rascunho vazio no aparelho: cliente, produtos do catálogo,
/// pagamento e frete são escolhidos lá dentro, sem depender de rede.
///
/// Devolve `true` se a lista de pedidos precisa recarregar. O segundo toque
/// enquanto o rascunho é criado não abre outra tela.
Future<bool> abrirNovoPedido(NavigatorState navegador, int sellerId) async {
  if (_criando) return false;
  _criando = true;

  final DraftOrder rascunho;
  try {
    rascunho = await DraftLocalDatasource().criar(
      codemp: _codemp,
      codvend: sellerId,
    );
  } finally {
    _criando = false;
  }

  if (!navegador.mounted) return false;
  final mudou = await navegador.push<bool>(
    MaterialPageRoute(builder: (_) => DraftOrderPage(uuid: rascunho.uuid)),
  );
  return mudou == true;
}

/// Empresa da sessão, do mesmo jeito que as outras telas do vendedor.
int get _codemp {
  try {
    return getIt<MenuCubit>().user?.company?.id.toInt() ?? 1;
  } catch (_) {
    return 1;
  }
}
