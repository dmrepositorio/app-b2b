// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/sales/data/datasources/cart_session.dart';
import 'package:app_jspecas/modules/sales/data/datasources/draft_local_datasource.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/draft_order_page.dart';

/// Depois do check-in: abre o pedido do cliente visitado — o rascunho aberto
/// dele, ou um novo já com o cliente escolhido.
///
/// `navigator` é o da aba quando a tela mora num Navigator aninhado (o painel
/// usa o da Home); sem ele, o da própria tela.
Future<void> abrirPedidoDoCliente(
  BuildContext context, {
  required int codparc,
  required String nome,
  required int codvend,
  NavigatorState? navigator,
}) async {
  final nav = navigator ?? Navigator.of(context);
  final codemp = getIt<MenuCubit>().user?.company?.id.toInt() ?? 1;

  final pedido = await DraftLocalDatasource().doCliente(
    codparc: codparc,
    nomeparc: nome,
    codemp: codemp,
    codvend: codvend,
  );
  CartSession.instance.anexar(pedido);

  await nav.push(
    MaterialPageRoute(builder: (_) => DraftOrderPage(uuid: pedido.uuid)),
  );
}
