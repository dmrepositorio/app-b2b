import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/modules/sales/data/datasources/draft_local_datasource.dart';
import 'package:app_jspecas/modules/stock/data/datasources/stock_datasource.dart';

/// Cache em memória dos códigos semelhantes (TGFPAL) por produto.
/// Evita bater na API toda vez que o vendedor confere a mesma peça.
final Map<int, Set<int>> _cacheSimilares = {};

/// Evita abrir duas confirmações simultâneas no toque duplo rápido.
final Set<int> _verificando = {};

/// Avisa o vendedor antes de incluir no carrinho um item igual ou semelhante
/// (TGFPAL) a outro que já está no pedido — mesmo comportamento do ERP.
///
/// Retorna `true` se pode adicionar (sem conflito ou confirmado pelo vendedor)
/// e `false` se cancelou.
Future<bool> confirmarItemDuplicado(
  BuildContext context, {
  required int codprod,
  required List<DraftItem> itensNoCarrinho,
  required StockDatasource api,
  Iterable<int> similaresConhecidos = const [],
  bool verificarIgual = false,
}) async {
  if (itensNoCarrinho.isEmpty) return true;
  if (_verificando.contains(codprod)) return false;
  _verificando.add(codprod);

  try {
    if (verificarIgual) {
      final igual = itensNoCarrinho.where((it) => it.codprod == codprod).toList();
      if (igual.isNotEmpty) {
        if (!context.mounted) return false;
        return await _mostrarDialogo(
          context,
          mensagem: 'O carrinho já possui este item.',
          conflitos: igual,
        );
      }
    }

    final conhecidos = <int>{
      ...similaresConhecidos,
      if (_cacheSimilares[codprod] case final salvo?) ...salvo,
    };

    var semelhantes = itensNoCarrinho.where((it) {
      if (it.codprod == codprod) return false;
      return conhecidos.contains(it.codprod) ||
          (_cacheSimilares[it.codprod]?.contains(codprod) ?? false);
    }).toList();

    if (semelhantes.isEmpty && !_cacheSimilares.containsKey(codprod)) {
      final daApi = await api.codigosSimilares(codprod);
      _cacheSimilares[codprod] = daApi;
      semelhantes = itensNoCarrinho
          .where((it) => it.codprod != codprod && daApi.contains(it.codprod))
          .toList();
    }

    if (semelhantes.isEmpty) return true;
    if (!context.mounted) return false;
    return await _mostrarDialogo(
      context,
      mensagem: 'O carrinho já possui um item semelhante.',
      conflitos: semelhantes,
    );
  } finally {
    _verificando.remove(codprod);
  }
}

/// Confirmação única para inclusão em lote (ex.: agente de orçamento) quando
/// algum item escolhido já está no carrinho.
Future<bool> confirmarItensRepetidosEmLote(
  BuildContext context, {
  required Iterable<int> codprodsNovos,
  required List<DraftItem> itensNoCarrinho,
}) async {
  if (itensNoCarrinho.isEmpty) return true;
  final novos = codprodsNovos.toSet();
  final repetidos =
      itensNoCarrinho.where((it) => novos.contains(it.codprod)).toList();
  if (repetidos.isEmpty) return true;
  if (!context.mounted) return false;
  return _mostrarDialogo(
    context,
    mensagem: repetidos.length == 1
        ? 'O carrinho já possui este item.'
        : 'O carrinho já possui ${repetidos.length} itens desta lista.',
    conflitos: repetidos,
  );
}

Future<bool> _mostrarDialogo(
  BuildContext context, {
  required String mensagem,
  required List<DraftItem> conflitos,
}) async {
  final confirmado = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.amber.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.warning_amber_rounded,
              color: Colors.amber.shade800,
              size: 22,
            ),
          ),
          const Gap(10),
          const Expanded(
            child: Text(
              'Confirmação',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              mensagem,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const Gap(10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: SoColor.offWhite,
                border: Border.all(color: SoColor.border),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < conflitos.length; i++) ...[
                    if (i > 0) const Gap(6),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '#${conflitos[i].codprod} ',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: SoColor.primary,
                            ),
                          ),
                          TextSpan(
                            text: conflitos[i].descricao,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          TextSpan(
                            text:
                                ' (${conflitos[i].quantidade} ${conflitos[i].codvol ?? 'UN'})',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Colors.green.shade800,
                            ),
                          ),
                        ],
                      ),
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ],
                ],
              ),
            ),
            const Gap(12),
            const Text(
              'Deseja continuar e adicionar o item?',
              style: TextStyle(fontSize: 13.5, color: SoColor.muted),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('OK'),
        ),
      ],
    ),
  );
  return confirmado ?? false;
}
