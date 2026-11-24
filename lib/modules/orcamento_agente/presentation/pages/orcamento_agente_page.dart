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
import 'package:app_jspecas/modules/sales/data/datasources/cart_session.dart';
import 'package:app_jspecas/modules/sales/presentation/confirmar_item_duplicado.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/draft_order_page.dart';
import 'package:app_jspecas/modules/stock/data/datasources/stock_datasource.dart';
import 'package:app_jspecas/modules/stock/presentation/widgets/product_order_row.dart';

/// Agente de orçamento: o vendedor cola o pedido do cliente (ou anexa a
/// planilha) e recebe cada peça com o preço do cliente escolhido.
///
/// Os orçamentos prontos ficam salvos e aparecem embaixo do formulário pelo
/// nome do arquivo. Aberto um, o vendedor marca os itens, acerta a quantidade
/// e manda os marcados para o carrinho. Item com mais de um produto possível
/// fica como dúvida até ele tocar na opção.
class OrcamentoAgentePage extends StatefulWidget {
  final OrcamentoAgenteDatasource? datasource;

  const OrcamentoAgentePage({super.key, this.datasource});

  @override
  State<OrcamentoAgentePage> createState() => _OrcamentoAgentePageState();
}

class _OrcamentoAgentePageState extends State<OrcamentoAgentePage> {
  final _texto = TextEditingController();
  final _busca = TextEditingController();
  final _moeda = NumberFormat.simpleCurrency(locale: 'pt_BR');
  final _data = DateFormat('dd/MM/yy HH:mm');

  ({String nome, List<int> bytes})? _planilha;
  ({int codparc, String nome})? _cliente;
  TrabalhoOrcamento? _trabalho;
  List<ResumoOrcamento> _lista = const [];
  String? _erro;
  bool _enviando = false;
  bool _criandoPedido = false;
  Timer? _consulta;

  /// Recarrega a lista enquanto um orçamento roda em segundo plano.
  Timer? _recarga;
  final Map<int, StockProduct> _escolhas = {};
  final Map<int, bool> _marcados = {};
  final Map<int, int> _quantidades = {};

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
  void initState() {
    super.initState();
    _carregarLista();
  }

  @override
  void dispose() {
    _consulta?.cancel();
    _recarga?.cancel();
    _texto.dispose();
    _busca.dispose();
    super.dispose();
  }

  Future<void> _carregarLista() async {
    try {
      final lista = await _api.listar();
      if (!mounted) return;
      setState(() => _lista = lista);
      _recarga?.cancel();
      if (lista.any((r) => r.rodando)) {
        _recarga = Timer(const Duration(seconds: 5), () {
          if (mounted && _trabalho == null) _carregarLista();
        });
      }
    } catch (_) {
      // Sem a lista, o formulário continua servindo.
    }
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
      allowedExtensions: const ['xlsx', 'csv', 'docx'],
      withData: true,
    );
    final f = r?.files.single;
    if (f?.bytes == null || !mounted) return;
    setState(() => _planilha = (nome: f!.name, bytes: f.bytes!));
  }

  void _limparEscolhas() {
    _escolhas.clear();
    _marcados.clear();
    _quantidades.clear();
    _busca.clear();
  }

  Future<void> _processar() async {
    setState(() {
      _enviando = true;
      _erro = null;
      _limparEscolhas();
    });
    try {
      final id = await _api.criar(
        texto: _texto.text,
        planilha: _planilha,
        codemp: _codemp,
        codparc: _cliente?.codparc,
      );
      if (!mounted) return;
      setState(() => _trabalho = TrabalhoOrcamento(
            id: id,
            nome: _planilha?.nome,
            codparc: _cliente?.codparc,
            status: 'lendo',
          ));
      _acompanhar();
    } on ServerException catch (e) {
      if (mounted) setState(() => _erro = e.message);
    } catch (_) {
      if (mounted) setState(() => _erro = 'Não foi possível falar com o agente.');
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  Future<void> _abrir(ResumoOrcamento r) async {
    setState(() {
      _erro = null;
      _limparEscolhas();
    });
    try {
      final t = await _api.consultar(r.id);
      if (!mounted) return;
      setState(() => _trabalho = t);
      if (t.rodando) _acompanhar();
    } on ServerException catch (e) {
      if (mounted) setState(() => _erro = e.message);
    } catch (_) {
      if (mounted) setState(() => _erro = 'Não foi possível abrir o orçamento.');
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

  void _voltar() {
    _consulta?.cancel();
    setState(() {
      _trabalho = null;
      _planilha = null;
      _erro = null;
      _limparEscolhas();
      _texto.clear();
    });
    _carregarLista();
  }

  StockProduct? _produtoDe(ItemOrcamento i) => _escolhas[i.linha] ?? i.produto;

  /// Encontrado vem marcado; dúvida, só depois de escolher a opção.
  bool _marcado(ItemOrcamento i) =>
      _produtoDe(i) != null &&
      (_marcados[i.linha] ?? i.situacao == SituacaoItem.encontrado);

  int _quantidadeDe(ItemOrcamento i) => _quantidades[i.linha] ?? i.quantidade;

  List<ItemOrcamento> get _escolhidos =>
      (_trabalho?.itens ?? const <ItemOrcamento>[]).where(_marcado).toList();

  double get _total => _escolhidos.fold(
        0,
        (soma, i) => soma + (_produtoDe(i)?.preco ?? 0) * _quantidadeDe(i),
      );

  Future<void> _copiar() async {
    final linhas = [
      for (final i in _escolhidos)
        () {
          final p = _produtoDe(i)!;
          final q = _quantidadeDe(i);
          final unit = p.preco == null ? 'sem preço' : _moeda.format(p.preco);
          final sub = p.preco == null ? '' : ' = ${_moeda.format(p.preco! * q)}';
          return '${q}x ${p.descrprod ?? ''} (${p.referencia ?? '#${p.codprod}'}) — $unit$sub';
        }(),
      'Total: ${_moeda.format(_total)}',
    ];
    await Clipboard.setData(ClipboardData(text: linhas.join('\n')));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Lista copiada.')));
  }

  /// Os marcados vão para o carrinho; o vendedor fecha o pedido de lá.
  Future<void> _criarPedido() async {
    final vend = _codvend;
    if (vend == null) {
      setState(() => _erro = 'Entre com um usuário de vendedor para criar o pedido.');
      return;
    }
    setState(() => _criandoPedido = true);
    try {
      final carrinho = CartSession.instance;
      await carrinho.garantir(codemp: _codemp, codvend: vend);
      if (!mounted) return;
      final confirmado = await confirmarItensRepetidosEmLote(
        context,
        codprodsNovos: _escolhidos.map((i) => _produtoDe(i)!.codprod),
        itensNoCarrinho: carrinho.atual?.itens ?? const [],
      );
      if (!confirmado || !mounted) return;
      await carrinho.somar(
        itens: [for (final i in _escolhidos) (_produtoDe(i)!, _quantidadeDe(i))],
        codemp: _codemp,
        codvend: vend,
      );
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => DraftOrderPage(uuid: carrinho.atual!.uuid),
        ),
      );
      await carrinho.recarregar();
    } finally {
      if (mounted) setState(() => _criandoPedido = false);
    }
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
          minLines: 6,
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
              ? 'Anexar planilha ou Word (.xlsx, .csv, .docx)'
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
        if (_lista.isNotEmpty) ...[
          const Gap(24),
          const SoSectionLabel('Orçamentos'),
          const Gap(8),
          for (final r in _lista) ...[
            SoCard(
              onTap: () => _abrir(r),
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.description_outlined, color: SoColor.muted),
                  const Gap(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.nome,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: SoColor.ink,
                          ),
                        ),
                        Text(
                          [
                            if (r.criadoEm != null) _data.format(r.criadoEm!),
                            r.codparc == null ? 'tabela base' : 'cliente #${r.codparc}',
                            r.pronto
                                ? '${r.itens} itens · ${r.encontrados} encontrados'
                                : r.status == 'erro'
                                    ? 'falhou'
                                    : 'processando…',
                          ].join(' · '),
                          style: const TextStyle(fontSize: 12, color: SoColor.muted),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: SoColor.muted),
                ],
              ),
            ),
            const Gap(8),
          ],
        ],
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

    final termo = _normalizar(_busca.text);
    final itens = termo.isEmpty
        ? t.itens
        : t.itens.where((i) => _textoDoItem(i).contains(termo)).toList();

    final grupos = [
      (SituacaoItem.encontrado, 'Encontrados'),
      (SituacaoItem.duvida, 'Dúvidas — escolha o produto'),
      (SituacaoItem.naoEncontrado, 'Não encontrados'),
    ];

    // Lista preguiçosa: o pedido de teste tem 500 itens.
    final linhas = <Widget Function()>[
      if (t.nome != null)
        () => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                t.nome!,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: SoColor.ink,
                ),
              ),
            ),
      if (t.rodando)
        () => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                  const Gap(6),
                  const Text(
                    'Pode sair desta tela: o orçamento continua e aparece na lista quando ficar pronto.',
                    style: TextStyle(fontSize: 12, color: SoColor.muted),
                  ),
                ],
              ),
            ),
      if (t.itens.isNotEmpty)
        () => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: SoSearchField(
                controller: _busca,
                hint: 'Procurar no pedido: código, peça, marca…',
                onChanged: (_) => setState(() {}),
              ),
            ),
      for (final (situacao, titulo) in grupos)
        ...() {
          final doGrupo = itens.where((i) => i.situacao == situacao).toList();
          if (doGrupo.isEmpty) return const <Widget Function()>[];
          return <Widget Function()>[
            () => Padding(
                  padding: const EdgeInsets.only(bottom: 8, top: 4),
                  child: SoSectionLabel('$titulo (${doGrupo.length})'),
                ),
            for (final i in doGrupo)
              () => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _ItemCard(
                      item: i,
                      escolhido: _escolhas[i.linha],
                      marcado: _marcado(i),
                      quantidade: _quantidadeDe(i),
                      moeda: _moeda,
                      onEscolher: (p) => setState(() {
                        _escolhas[i.linha] = p;
                        _marcados[i.linha] = true;
                      }),
                      onMarcar: (v) => setState(() => _marcados[i.linha] = v),
                      onQuantidade: (q) => setState(() => _quantidades[i.linha] = q),
                    ),
                  ),
          ];
        }(),
      if (termo.isNotEmpty && itens.isEmpty)
        () => Text(
              'Nenhum item do pedido bate com “${_busca.text}”.',
              style: const TextStyle(color: SoColor.muted),
            ),
    ];

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: linhas.length,
      itemBuilder: (_, ix) => linhas[ix](),
    );
  }

  Widget _rodape() {
    final pronto = _trabalho?.status == 'pronto';
    final n = _escolhidos.length;
    return SafeArea(
      top: false,
      child: Container(
        color: SoColor.card,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$n ${n == 1 ? 'item' : 'itens'} · Total ${_moeda.format(_total)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: SoColor.ink,
                    ),
                  ),
                ),
                SoButton(
                  label: 'Voltar',
                  variant: SoButtonVariant.ghost,
                  height: 40,
                  onPressed: _voltar,
                ),
                const Gap(8),
                SoButton(
                  label: 'Copiar',
                  variant: SoButtonVariant.outline,
                  height: 40,
                  onPressed: pronto && n > 0 ? _copiar : null,
                ),
              ],
            ),
            const Gap(8),
            SoButton(
              label: 'Criar pedido',
              icon: Icons.shopping_cart_outlined,
              loading: _criandoPedido,
              onPressed: pronto && n > 0 ? _criarPedido : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// Minúsculas e sem acento, para "valvula" achar "VÁLVULA".
String _normalizar(String s) {
  const de = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
  const para = 'aaaaaeeeeiiiiooooouuuucn';
  final b = StringBuffer();
  for (final c in s.toLowerCase().trim().split('')) {
    final ix = de.indexOf(c);
    b.write(ix >= 0 ? para[ix] : c);
  }
  return b.toString();
}

/// Tudo o que a busca do pedido olha: o que o cliente pediu e os produtos.
String _textoDoItem(ItemOrcamento i) => _normalizar([
      i.codigo,
      i.descricao,
      for (final p in [if (i.produto != null) i.produto!, ...i.opcoes]) ...[
        '${p.codprod}',
        p.descrprod,
        p.referencia,
        p.marca,
      ],
    ].whereType<String>().join(' '));

class _ItemCard extends StatelessWidget {
  final ItemOrcamento item;
  final StockProduct? escolhido;
  final bool marcado;
  final int quantidade;
  final NumberFormat moeda;
  final ValueChanged<StockProduct> onEscolher;
  final ValueChanged<bool> onMarcar;
  final ValueChanged<int> onQuantidade;

  const _ItemCard({
    required this.item,
    required this.escolhido,
    required this.marcado,
    required this.quantidade,
    required this.moeda,
    required this.onEscolher,
    required this.onMarcar,
    required this.onQuantidade,
  });

  @override
  Widget build(BuildContext context) {
    final produto = escolhido ?? item.produto;
    final pedido = [item.codigo, item.descricao].whereType<String>().join(' · ');
    final passo = produto?.agrupamentoMinimo ?? 1;

    return Opacity(
      opacity: produto != null && !marcado ? 0.6 : 1,
      child: SoCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (produto != null)
                  SizedBox(
                    width: 32,
                    height: 24,
                    child: Checkbox(
                      value: marcado,
                      activeColor: SoColor.primary,
                      onChanged: (v) => onMarcar(v ?? false),
                    ),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'L${item.linha} · ${item.quantidade}× $pedido',
                        style: const TextStyle(fontSize: 12, color: SoColor.muted),
                      ),
                      if (item.nota != null)
                        Text(
                          item.nota!,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: SoColor.primary,
                          ),
                        ),
                      if (produto != null) ...[
                        const Gap(4),
                        _Produto(produto: produto),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (produto != null) ...[
              const Gap(8),
              Row(
                children: [
                  _Stepper(
                    quantidade: quantidade,
                    onMenos: quantidade <= passo
                        ? null
                        : () => onQuantidade(quantidade - passo),
                    onMais: () => onQuantidade(quantidade + passo),
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Unit. ',
                            style: TextStyle(fontSize: 12, color: SoColor.muted),
                          ),
                          PrecoProduto(
                            produto: produto,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: SoColor.ink,
                            ),
                          ),
                        ],
                      ),
                      if (produto.preco != null)
                        Text(
                          'Subtotal ${moeda.format(produto.preco! * quantidade)}',
                          style: const TextStyle(fontSize: 12, color: SoColor.muted),
                        ),
                    ],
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
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    moeda.format(o.preco),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: SoColor.ink,
                                    ),
                                  ),
                                  const Text(
                                    'unitário',
                                    style: TextStyle(fontSize: 11, color: SoColor.muted),
                                  ),
                                ],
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
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  final int quantidade;
  final VoidCallback? onMenos;
  final VoidCallback onMais;

  const _Stepper({
    required this.quantidade,
    required this.onMenos,
    required this.onMais,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: SoColor.border),
        borderRadius: BorderRadius.circular(SoRadius.md),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: onMenos,
            icon: const Icon(Icons.remove, size: 16),
            tooltip: 'Diminuir',
            visualDensity: VisualDensity.compact,
          ),
          SizedBox(
            width: 32,
            child: Text(
              '$quantidade',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            onPressed: onMais,
            icon: const Icon(Icons.add, size: 16),
            tooltip: 'Aumentar',
            visualDensity: VisualDensity.compact,
          ),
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Image.network(
              stockProductImageUrl(produto.codprod),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const ColoredBox(
                color: SoColor.offWhite,
                child: Icon(Icons.image_outlined, color: SoColor.muted),
              ),
            ),
          ),
        ),
        const Gap(10),
        Expanded(
          child: Column(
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
          ),
        ),
      ],
    );
  }
}
