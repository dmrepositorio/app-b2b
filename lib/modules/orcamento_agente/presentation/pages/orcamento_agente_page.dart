// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:file_picker/file_picker.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_picker.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/orcamento_agente/data/datasources/orcamento_agente_datasource.dart';
import 'package:app_jspecas/modules/stock/data/datasources/stock_datasource.dart';
import 'package:app_jspecas/modules/stock/presentation/widgets/product_order_row.dart';

/// Agente de orçamento: o vendedor cola o pedido do cliente (ou anexa a
/// planilha) e recebe cada peça com o preço do cliente escolhido.
///
/// Só consulta — não mexe no carrinho. Item com mais de um produto possível
/// fica como dúvida; o vendedor toca na opção e ela entra no total só aqui.
class OrcamentoAgentePage extends StatefulWidget {
  final OrcamentoAgenteDatasource? datasource;

  const OrcamentoAgentePage({super.key, this.datasource});

  @override
  State<OrcamentoAgentePage> createState() => _OrcamentoAgentePageState();
}

class _OrcamentoAgentePageState extends State<OrcamentoAgentePage> {
  final _texto = TextEditingController();
  final _moeda = NumberFormat.simpleCurrency(locale: 'pt_BR');

  ({String nome, List<int> bytes})? _planilha;
  ({int codparc, String nome})? _cliente;
  TrabalhoOrcamento? _trabalho;
  String? _erro;
  bool _enviando = false;
  Timer? _consulta;
  final Map<int, StockProduct> _escolhas = {};

  OrcamentoAgenteDatasource get _api =>
      widget.datasource ??
      OrcamentoAgenteDatasource(restClient: getIt<RestClient>());

  int get _codemp {
    try {
      return getIt<MenuCubit>().user?.company?.id.toInt() ?? 1;
    } catch (_) {
      return 1;
    }
  }

  int? get _codvend {
    try {
      return getIt<MenuCubit>().user?.sellerId?.toInt();
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _consulta?.cancel();
    _texto.dispose();
    super.dispose();
  }

  Future<void> _escolherCliente() async {
    final vend = _codvend;
    if (vend == null) return;
    final c = await CustomerPicker.show(context, sellerId: vend);
    if (c == null || !mounted) return;
    setState(() => _cliente = (codparc: c.codparc, nome: c.nome));
  }

  Future<void> _anexar() async {
    final r = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['xlsx', 'csv'],
      withData: true,
    );
    final f = r?.files.single;
    if (f?.bytes == null || !mounted) return;
    setState(() => _planilha = (nome: f!.name, bytes: f.bytes!));
  }

  Future<void> _processar() async {
    setState(() {
      _enviando = true;
      _erro = null;
      _escolhas.clear();
    });
    try {
      final id = await _api.criar(
        texto: _texto.text,
        planilha: _planilha,
        codemp: _codemp,
        codparc: _cliente?.codparc,
      );
      if (!mounted) return;
      setState(() => _trabalho = TrabalhoOrcamento(id: id, status: 'lendo'));
      _acompanhar();
    } on ServerException catch (e) {
      if (mounted) setState(() => _erro = e.message);
    } catch (_) {
      if (mounted) setState(() => _erro = 'Não foi possível falar com o agente.');
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  /// 500 itens levam uns minutos: pergunta o andamento a cada 2 s.
  void _acompanhar() {
    _consulta?.cancel();
    _consulta = Timer(const Duration(seconds: 2), () async {
      final atual = _trabalho;
      if (atual == null) return;
      try {
        final t = await _api.consultar(atual.id);
        if (!mounted) return;
        setState(() => _trabalho = t);
        if (t.rodando) _acompanhar();
      } on ServerException catch (e) {
        if (mounted) setState(() => _erro = e.message);
      } catch (_) {
        // Sem sinal por um instante: tenta de novo.
        if (mounted) _acompanhar();
      }
    });
  }

  void _novo() {
    _consulta?.cancel();
    setState(() {
      _trabalho = null;
      _planilha = null;
      _erro = null;
      _escolhas.clear();
      _texto.clear();
    });
  }

  StockProduct? _produtoDe(ItemOrcamento i) => _escolhas[i.linha] ?? i.produto;

  double get _total => (_trabalho?.itens ?? const <ItemOrcamento>[]).fold(
        0,
        (soma, i) => soma + (_produtoDe(i)?.preco ?? 0) * i.quantidade,
      );

  Future<void> _copiar() async {
    final linhas = [
      for (final i in _trabalho!.itens)
        () {
          final p = _produtoDe(i);
          final pedido = i.codigo ?? i.descricao ?? '';
          if (p == null) {
            return '${i.quantidade}x $pedido — '
                '${i.situacao == SituacaoItem.duvida ? 'DÚVIDA' : 'NÃO ENCONTRADO'}';
          }
          final preco = p.preco == null ? 'sem preço' : _moeda.format(p.preco);
          return '${i.quantidade}x ${p.descrprod ?? ''} (${p.referencia ?? '#${p.codprod}'}) — $preco';
        }(),
      'Total: ${_moeda.format(_total)}',
    ];
    await Clipboard.setData(ClipboardData(text: linhas.join('\n')));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Lista copiada.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SoColor.background,
      appBar: const SoHeader(
        title: 'Agente de orçamento',
        kind: SoPageKind.sub,
        showBack: true,
      ),
      body: _trabalho == null ? _formulario() : _resultado(),
      bottomNavigationBar: _trabalho == null ? null : _rodape(),
    );
  }

  Widget _formulario() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SoCard(
          onTap: _escolherCliente,
          child: Row(
            children: [
              const SoIconBubble(Icons.storefront_outlined),
              const Gap(12),
              Expanded(
                child: Text(
                  _cliente == null
                      ? 'Escolher cliente (sem cliente: tabela base)'
                      : '${_cliente!.nome} #${_cliente!.codparc}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: SoColor.ink,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: SoColor.muted),
            ],
          ),
        ),
        const Gap(16),
        TextField(
          controller: _texto,
          enabled: _planilha == null,
          minLines: 8,
          maxLines: 14,
          onChanged: (_) => setState(() {}),
          decoration: soInputDecoration(
            hint: '2 pastilha freio gol g5\nF000ZS0210 - 1 un\n…',
            label: 'Cole o pedido do cliente',
          ),
        ),
        const Gap(12),
        SoButton(
          label: _planilha == null
              ? 'Anexar planilha (.xlsx ou .csv)'
              : 'Planilha: ${_planilha!.nome}',
          icon: Icons.attach_file_rounded,
          variant: SoButtonVariant.outline,
          onPressed: _planilha == null
              ? _anexar
              : () => setState(() => _planilha = null),
        ),
        if (_erro != null) ...[
          const Gap(12),
          SoNotice(icon: Icons.error_outline_rounded, text: _erro!),
        ],
        const Gap(16),
        SoButton(
          label: 'Montar orçamento',
          loading: _enviando,
          onPressed: _planilha == null && _texto.text.trim().isEmpty
              ? null
              : _processar,
        ),
      ],
    );
  }

  Widget _resultado() {
    final t = _trabalho!;
    if (t.status == 'erro' || _erro != null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SoNotice(
            icon: Icons.error_outline_rounded,
            text: _erro ?? t.erro ?? 'O agente falhou.',
          ),
        ],
      );
    }

    final grupos = [
      (SituacaoItem.encontrado, 'Encontrados'),
      (SituacaoItem.duvida, 'Dúvidas — escolha o produto'),
      (SituacaoItem.naoEncontrado, 'Não encontrados'),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        if (t.rodando) ...[
          Text(
            t.status == 'lendo'
                ? 'Lendo o pedido…'
                : 'Buscando ${t.feitos} de ${t.total} itens…',
            style: const TextStyle(color: SoColor.muted),
          ),
          const Gap(8),
          LinearProgressIndicator(
            value: t.total == 0 ? null : t.feitos / t.total,
            color: SoColor.primary,
            backgroundColor: SoColor.primaryTint,
          ),
          const Gap(16),
        ],
        for (final (situacao, titulo) in grupos)
          ..._grupo(t.itens.where((i) => i.situacao == situacao).toList(), titulo),
      ],
    );
  }

  List<Widget> _grupo(List<ItemOrcamento> itens, String titulo) {
    if (itens.isEmpty) return const [];
    return [
      SoSectionLabel('$titulo (${itens.length})'),
      const Gap(8),
      for (final i in itens) ...[
        _ItemCard(
          item: i,
          escolhido: _escolhas[i.linha],
          moeda: _moeda,
          onEscolher: (p) => setState(() => _escolhas[i.linha] = p),
        ),
        const Gap(8),
      ],
      const Gap(12),
    ];
  }

  Widget _rodape() {
    final pronto = _trabalho?.status == 'pronto';
    return SafeArea(
      top: false,
      child: Container(
        color: SoColor.card,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Total ${_moeda.format(_total)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: SoColor.ink,
                ),
              ),
            ),
            SoButton(
              label: 'Novo',
              variant: SoButtonVariant.ghost,
              height: 40,
              onPressed: _novo,
            ),
            const Gap(8),
            SoButton(
              label: 'Copiar',
              height: 40,
              onPressed: pronto ? _copiar : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  final ItemOrcamento item;
  final StockProduct? escolhido;
  final NumberFormat moeda;
  final ValueChanged<StockProduct> onEscolher;

  const _ItemCard({
    required this.item,
    required this.escolhido,
    required this.moeda,
    required this.onEscolher,
  });

  @override
  Widget build(BuildContext context) {
    final produto = escolhido ?? item.produto;
    final pedido = [item.codigo, item.descricao].whereType<String>().join(' · ');

    return SoCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'L${item.linha} · ${item.quantidade}× $pedido',
            style: const TextStyle(fontSize: 12, color: SoColor.muted),
          ),
          if (produto != null) ...[
            const Gap(4),
            _Produto(produto: produto),
            const Gap(4),
            Row(
              children: [
                PrecoProduto(produto: produto),
                const Spacer(),
                if (produto.preco != null)
                  Text(
                    moeda.format(produto.preco! * item.quantidade),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: SoColor.ink,
                    ),
                  ),
              ],
            ),
          ],
          if (item.situacao == SituacaoItem.duvida) ...[
            const Gap(8),
            for (final o in item.opcoes)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Material(
                  color: escolhido?.codprod == o.codprod
                      ? SoColor.primaryTint
                      : SoColor.background,
                  borderRadius: BorderRadius.circular(SoRadius.md),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(SoRadius.md),
                    onTap: () => onEscolher(o),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        children: [
                          Expanded(child: _Produto(produto: o)),
                          if (o.preco != null)
                            Text(
                              moeda.format(o.preco),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: SoColor.ink,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _Produto extends StatelessWidget {
  final StockProduct produto;

  const _Produto({required this.produto});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          produto.descrprod ?? '#${produto.codprod}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: SoColor.ink,
          ),
        ),
        Text(
          '#${produto.codprod} · ${produto.referencia ?? '—'} · '
          '${produto.marca ?? '—'} · estoque ${produto.disponivel.toStringAsFixed(0)}',
          style: const TextStyle(fontSize: 12, color: SoColor.muted),
        ),
      ],
    );
  }
}
