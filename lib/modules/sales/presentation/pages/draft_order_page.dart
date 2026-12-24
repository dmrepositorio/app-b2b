import 'dart:async';
// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

// Project imports:
import 'package:app_jspecas/core/config/marca.dart';
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_picker.dart';
import 'package:app_jspecas/modules/sales/data/datasources/cart_session.dart';
import 'package:app_jspecas/modules/sales/data/datasources/draft_local_datasource.dart';
import 'package:app_jspecas/modules/sales/data/datasources/orcamento_datasource.dart';
import 'package:app_jspecas/modules/sales/data/datasources/sales_datasource.dart';
import 'package:app_jspecas/modules/sales/presentation/orcamento_pdf_helper.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/pix_page.dart';
import 'package:app_jspecas/modules/stock/data/datasources/catalog_local_datasource.dart';
import 'package:app_jspecas/modules/stock/data/datasources/stock_datasource.dart';
import 'package:app_jspecas/modules/stock/presentation/pages/product_picker_page.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

/// Monta e edita o rascunho — **tudo no aparelho**.
///
/// Cliente, item, quantidade, pagamento e frete gravam no SQLite na hora, sem
/// rede: é isso que faz a tela responder instantaneamente e o vendedor
/// trabalhar na rua sem sinal. A única ida ao ERP é o "Enviar pedido".
class DraftOrderPage extends StatefulWidget {
  final String uuid;
  final SalesDatasource? datasource;

  /// Bancos do aparelho. Nulos = os de verdade; o teste injeta os seus.
  final DraftLocalDatasource? local;
  final CatalogLocalDatasource? catalogo;

  const DraftOrderPage({
    super.key,
    required this.uuid,
    this.datasource,
    this.local,
    this.catalogo,
  });

  @override
  State<DraftOrderPage> createState() => _DraftOrderPageState();
}

class _DraftOrderPageState extends State<DraftOrderPage> {
  late final _local = widget.local ?? DraftLocalDatasource();
  late final _catalogo = widget.catalogo ?? CatalogLocalDatasource();

  DraftOrder? _rascunho;
  List<Negotiation> _pagamentos = [];
  bool _enviando = false;
  bool _gerandoOrcamento = false;
  String? _erro;
  String _buscaItem = '';

  /// Observação do pedido. Grava no rascunho ao digitar, com uma pausa, para
  /// não reescrever o banco a cada letra.
  final _observacao = TextEditingController();
  Timer? _gravarObservacao;

  /// Situação, crédito e cidade do cliente escolhido. Nula sem rede: o
  /// rascunho é offline, e o aviso só aparece quando a API responde.
  SituacaoCliente? _situacao;

  /// Percentual da tabela de preço do cliente. Nulo = tabela base. É o que
  /// transforma o preço do catálogo no preço deste cliente, offline.
  double? _percentual;

  SalesDatasource get _api =>
      widget.datasource ?? SalesDatasource(restClient: getIt<RestClient>());

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    _gravarObservacao?.cancel();
    _observacao.dispose();
    super.dispose();
  }

  void _observacaoMudou(String texto) {
    _gravarObservacao?.cancel();
    _gravarObservacao = Timer(const Duration(milliseconds: 600), () {
      if (!mounted || _rascunho == null) return;
      if ((_rascunho!.observacao ?? '') == texto) return;
      _alterar(_com(observacao: texto));
    });
  }

  Future<void> _carregar() async {
    final rascunho = await _local.porUuid(widget.uuid);
    final pagamentos = await _formasDePagamento(rascunho?.codvend);
    final percentual = await _percentualDe(rascunho?.codparc);

    if (!mounted) return;
    setState(() {
      _rascunho = rascunho;
      _pagamentos = pagamentos;
      _percentual = percentual;
    });
    _observacao.text = rascunho?.observacao ?? '';
    if (rascunho != null) CartSession.instance.anexar(rascunho);
    _carregarSituacao(rascunho?.codparc);
  }

  Future<void> _carregarSituacao(int? codparc) async {
    if (mounted) setState(() => _situacao = null);
    if (codparc == null) return;

    SituacaoCliente? situacao;
    try {
      situacao = await _api.situacaoCliente(codparc);
    } catch (_) {
      // Sem rede ou sem acesso: o rascunho segue sem o aviso.
      return;
    }
    if (!mounted || _rascunho?.codparc != codparc) return;
    setState(() => _situacao = situacao);
  }

  /// Percentual da tabela do cliente, do aparelho. Nulo quando não há cliente,
  /// quando ele usa a tabela base ou quando a tabela dele não é derivável por
  /// percentual — nesse último caso quem acerta o preço é o ERP, no envio.
  Future<double?> _percentualDe(int? codparc) async {
    if (codparc == null) return null;

    final cliente = await _catalogo.clientePorCodigo(codparc);
    final codtab = cliente?['codtab'] as int?;

    if (codtab == null || codtab == 0) return null;
    return _catalogo.percentualDaTabela(codtab);
  }

  /// Baixadas na carga vêm primeiro: é consulta local, responde na hora e
  /// funciona sem sinal. A rede só entra se o aparelho não tiver nenhuma.
  Future<List<Negotiation>> _formasDePagamento(int? codvend) async {
    final linhas = await _catalogo.negociacoes();

    if (linhas.isNotEmpty) {
      return linhas
          .map((l) => Negotiation(
                codtipvenda: l['codtipvenda'] as int,
                descricao: (l['descricao'] as String?) ?? '',
                doVendedor: l['do_vendedor'] == 1,
                pix: l['pix'] == 1,
                juroNoPreco: (l['juro_no_preco'] as num?)?.toDouble() ?? 0,
                descontoMaximo: (l['desconto_maximo'] as num?)?.toDouble(),
                valorMaximo: (l['valor_maximo'] as num?)?.toDouble(),
              ))
          .toList();
    }

    if (codvend == null) return [];

    try {
      return await _api.negotiations(codvend);
    } catch (_) {
      return [];
    }
  }

  /// Toda edição passa por aqui: muda em memória, grava no banco e redesenha.
  /// Escrita local custa milissegundos — não há por que adiar nem agrupar.
  Future<void> _alterar(DraftOrder novo) async {
    setState(() {
      _rascunho = novo;
      _erro = null;
    });
    await _local.salvar(novo);
    // O que acabou de gravar é o próprio `novo`: entrega direto à sessão em
    // vez de reler do banco.
    CartSession.instance.anexar(novo);
  }

  DraftOrder _com({
    int? codparc,
    String? nomeparc,
    int? codtipvenda,
    String? pagamento,
    double? frete,
    int? codparctransp,
    String? nometransp,
    String? ciffob,
    EnderecoEntrega? endereco,
    PedidoPrincipal? principal,
    bool? aguardaComplemento,
    String? observacao,
    List<DraftItem>? itens,

    /// Deixa de ser complemento (troca de cliente, X no campo).
    bool semPrincipal = false,

    /// Volta para o endereço do cadastro do cliente (troca de cliente).
    bool enderecoDoCadastro = false,

    /// Volta para a transportadora do cadastro do cliente, sem frete
    /// estimado — nulo nos campos acima significa "manter", então limpar
    /// precisa de um sinal à parte.
    bool transportadoraDoCadastro = false,
  }) {
    final r = _rascunho!;

    return DraftOrder(
      uuid: r.uuid,
      codparc: codparc ?? r.codparc,
      nomeparc: nomeparc ?? r.nomeparc,
      codtipvenda: codtipvenda ?? r.codtipvenda,
      pagamento: pagamento ?? r.pagamento,
      frete: transportadoraDoCadastro ? 0 : (frete ?? r.frete),
      codemp: r.codemp,
      codvend: r.codvend,
      codparctransp:
          transportadoraDoCadastro ? null : (codparctransp ?? r.codparctransp),
      nometransp:
          transportadoraDoCadastro ? null : (nometransp ?? r.nometransp),
      ciffob: transportadoraDoCadastro ? null : (ciffob ?? r.ciffob),
      codcontatoEntrega: enderecoDoCadastro
          ? null
          : (endereco != null ? endereco.codcontato : r.codcontatoEntrega),
      enderecoEntrega: enderecoDoCadastro
          ? null
          : (endereco != null ? _rotuloEndereco(endereco) : r.enderecoEntrega),
      codcidEntrega: enderecoDoCadastro
          ? null
          : (endereco != null ? endereco.codcid : r.codcidEntrega),
      cidadeEntrega: enderecoDoCadastro
          ? null
          : (endereco != null ? endereco.cidade : r.cidadeEntrega),
      nunotaPrincipal:
          semPrincipal ? null : (principal?.nunota ?? r.nunotaPrincipal),
      // "Aguarda complemento" é do principal: complemento não marca.
      aguardaComplemento: principal != null
          ? false
          : (aguardaComplemento ?? r.aguardaComplemento),
      observacao: observacao ?? r.observacao,
      // Toda edição sobe a revisão: é o que diz à API que o rascunho mudou.
      // Sem isso, um envio que gravou e falhou no confirmar deixava a troca
      // de pagamento/frete/transportadora presa no pedido antigo — a API via
      // a mesma revisão e devolvia o que já existia.
      revisao: r.revisao + 1,
      atualizadoEm: DateTime.now(),
      itens: itens ?? r.itens,
    );
  }

  Future<void> _escolherCliente() async {
    final escolhido = await CustomerPicker.show(
      context,
      sellerId: _rascunho!.codvend,
    );

    if (escolhido == null || !mounted) return;

    // Trocar de cliente troca a tabela, e a tabela troca o preço de tudo que
    // já está no pedido — senão o vendedor fecharia com o valor do cliente
    // anterior.
    final percentual = await _percentualDe(escolhido.codparc);
    if (!mounted) return;
    setState(() => _percentual = percentual);

    // A entrega é por cidade do cliente: a escolhida para o anterior pode
    // nem atender o novo.
    await _alterar(_com(
      codparc: escolhido.codparc,
      nomeparc: escolhido.nome,
      itens: _rascunho!.itens.map((i) => i.comPercentual(percentual)).toList(),
      transportadoraDoCadastro: true,
      enderecoDoCadastro: true,
      semPrincipal: true,
    ));
    _carregarSituacao(escolhido.codparc);
  }

  /// Lista longa demais para rolar: são centenas de negociações com nomes
  /// parecidos ("VENDA - 28", "VENDA - 28/42", "VENDA - 28/42/56"). Digitar
  /// dois dígitos acha mais rápido do que procurar com o olho.
  Future<void> _escolherPagamento() async {
    final escolhida = await showSoDrawer<Negotiation>(
      context: context,
      title: 'Forma de pagamento',
      builder: (_) => _PagamentoPicker(opcoes: _pagamentos),
    );

    if (escolhida == null || !mounted) return;

    await _alterar(_com(
      codtipvenda: escolhida.codtipvenda,
      pagamento: escolhida.descricao,
    ));
  }

  /// Mesma lista do ERP: as formas de entrega que atendem a cidade do
  /// cliente, com o frete calculado para o total atual do carrinho. Abrir de
  /// novo recalcula — o total muda o valor e pode virar FOB em CIF.
  Future<void> _escolherEntrega() async {
    final r = _rascunho!;
    // Complemento usa a transportadora do principal, quando ele tem uma.
    if (r.nunotaPrincipal != null && r.codparctransp != null) return;
    final escolhida = await showSoDrawer<OpcaoEntrega>(
      context: context,
      title: 'Entrega',
      subtitle: r.codparc == null
          ? null
          : 'Frete estimado para ${_moeda(r.totalItens)} em itens',
      builder: (_) => r.codparc == null
          ? const _AvisoEntrega(
              icon: Icons.person_search_outlined,
              texto: 'Escolha o cliente primeiro: as opções de entrega '
                  'dependem da cidade dele.',
            )
          : _EntregaPicker(
              api: _api,
              codparc: r.codparc!,
              codcid: r.codcidEntrega,
              total: r.totalItens,
              escolhida: r.codparctransp,
            ),
    );

    if (escolhida == null || !mounted) return;

    await _alterar(_com(
      codparctransp: escolhida.codparc,
      nometransp: escolhida.nome,
      ciffob: escolhida.cifFob,
      frete: escolhida.vlrfrete,
    ));
  }

  /// Cidade e endereço de entrega, antes da transportadora: a cidade decide
  /// quem entrega e o frete. Trocar volta a transportadora para a escolher de
  /// novo — a anterior pode nem atender a cidade nova.
  Future<void> _escolherEndereco() async {
    final r = _rascunho!;
    // Complemento entrega onde o principal entrega: o campo fica travado.
    if (r.codparc == null || r.nunotaPrincipal != null) return;

    final escolhido = await showSoDrawer<EnderecoEntrega>(
      context: context,
      title: 'Endereço de entrega',
      subtitle: 'Só na UF do cliente',
      builder: (_) => _EnderecoPicker(
        api: _api,
        codparc: r.codparc!,
        codcid: r.codcidEntrega,
        codcontato: r.codcontatoEntrega,
      ),
    );

    if (escolhido == null || !mounted) return;

    if (escolhido.codcontato == null) {
      await _alterar(_com(enderecoDoCadastro: true, transportadoraDoCadastro: true));
    } else {
      await _alterar(_com(endereco: escolhido, transportadoraDoCadastro: true));
    }
  }

  /// Nº do pedido principal: validado na API (existe, é deste cliente,
  /// aguarda complemento, não faturado). Válido, o rascunho vira complemento
  /// e herda endereço e transportadora do principal.
  Future<void> _escolherPrincipal() async {
    final r = _rascunho!;
    if (r.codparc == null) return;

    final principal = await showSoDrawer<PedidoPrincipal>(
      context: context,
      title: 'Pedido principal',
      subtitle: 'Este pedido vira complemento dele',
      builder: (_) => _PrincipalPicker(api: _api, codparc: r.codparc!),
    );
    if (principal == null || !mounted) return;

    final herdado = principal.codcontatoEntrega;
    await _alterar(_com(
      principal: principal,
      enderecoDoCadastro: herdado == null,
      endereco: herdado == null
          ? null
          : EnderecoEntrega(
              codcontato: herdado,
              descricao: principal.enderecoEntrega,
              cidade: principal.cidadeEntrega,
            ),
      transportadoraDoCadastro: principal.codparctransp == null,
      codparctransp: principal.codparctransp,
      nometransp: principal.nometransp,
    ));
  }

  /// Negociação do rascunho é Pix? Olha a lista do aparelho, que é de onde a
  /// escolha saiu.
  bool _ehPix(int? codtipvenda) =>
      _pagamentos.any((n) => n.codtipvenda == codtipvenda && n.pix);

  /// Negociação escolhida no rascunho; nula sem escolha.
  Negotiation? get _negociacao {
    for (final n in _pagamentos) {
      if (n.codtipvenda == _rascunho?.codtipvenda) return n;
    }
    return null;
  }

  /// Preço do ERP para o item, referência do ajuste. Sem negociação, o de
  /// tabela.
  double _referencia(DraftItem item) =>
      item.precoErp(_negociacao?.juroNoPreco ?? 0);

  /// Desconto acima do que a negociação aceita: o pedido sobe, mas o ERP
  /// pede liberação. O app só avisa.
  bool _passaDoLimite(DraftItem item) {
    final desconto = item.efeitoDoAjuste(_referencia(item)).desconto;
    return desconto != null &&
        descontoPassaDoLimite(desconto, _negociacao?.descontoMaximo);
  }

  /// "desconto 4,03%" / "excedente R$ 0,79/PC"; nulo sem efeito.
  String? _efeito(DraftItem item) {
    final e = item.efeitoDoAjuste(_referencia(item));
    if (e.excedente != null) {
      return 'excedente ${_moeda(e.excedente!)}/${item.codvol ?? 'un'}';
    }
    if (e.desconto == null) return null;
    return _passaDoLimite(item)
        ? 'desconto ${_pct(e.desconto!)} passa do limite '
            '(${_pct(_negociacao!.descontoMaximo!)}): vai para '
            'liberação no ERP'
        : 'desconto ${_pct(e.desconto!)}';
  }

  /// Vendedor combina o preço unitário do item. Vazio = preço do ERP.
  /// Produto em promoção não aceita (a API recusa).
  Future<void> _ajustarPreco(DraftItem item) async {
    final r = _rascunho!;
    final promocoes =
        await StockDatasource(restClient: _api.restClient).promocoes(
      codprods: [item.codprod],
      codemp: r.codemp,
      codparc: r.codparc,
    );
    if (!mounted) return;
    if (promocoes.containsKey(item.codprod)) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(const SnackBar(
          content: Text(
              'Produto em promoção: o preço não pode ser alterado.'),
        ));
      return;
    }

    final escolha = await showDialog<({double? preco})>(
      context: context,
      builder: (_) => _AjustePrecoDialog(
        item: item,
        referencia: _referencia(item),
        efeito: _efeito,
        passaDoLimite: _passaDoLimite,
      ),
    );
    if (escolha == null || !mounted) return;

    await _alterar(_com(
      itens: _rascunho!.itens
          .map((i) =>
              i.codprod == item.codprod ? i.comPrecoAjustado(escolha.preco) : i)
          .toList(),
    ));
  }

  /// Aumento de preço com o total estimado acima do teto da negociação: a
  /// API recusa. Avisa antes; `true` = seguir com o envio.
  Future<bool> _confereValorMaximo(DraftOrder r) async {
    final maximo = _negociacao?.valorMaximo;
    if (maximo == null) return true;
    final aumentou = r.itens.any(
        (i) => i.efeitoDoAjuste(_referencia(i)).excedente != null);
    if (!aumentou) return true;

    final total = r.itens.fold<double>(
          0,
          (s, i) => s + i.quantidade * (i.precoAjustado ?? _referencia(i)),
        ) +
        _freteCobrado(r.frete, r.ciffob);
    if (total <= maximo) return true;

    final seguir = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Acima do máximo da negociação'),
        content: Text(
          'Com o preço ajustado o pedido fica em cerca de ${_moeda(total)}, '
          'acima do máximo da negociação (${_moeda(maximo)}). O ERP deve '
          'recusar o envio.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text('Enviar assim'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Revisar preços'),
          ),
        ],
      ),
    );
    return seguir == true;
  }

  Future<void> _adicionarProdutos() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductPickerPage(
          percentualTabela: _percentual,
          jaNoPedido: _rascunho!.itens.map((i) => i.codprod).toSet(),
        ),
      ),
    );
    if (!mounted) return;
    await _carregar();
  }

  /// Anda de acordo com o múltiplo de venda: o ERP recusa quantidade que não
  /// seja múltipla, e o vendedor só descobriria no envio.
  Future<void> _mudarQuantidade(DraftItem item, int passos) async {
    final passo = item.agrupamentoMinimo;
    final nova = item.quantidade + passos * passo;
    if (nova < passo) return;

    await _alterar(_com(
      itens: _rascunho!.itens
          .map((i) => i.codprod == item.codprod ? i.comQuantidade(nova) : i)
          .toList(),
    ));
  }

  /// Quantidade digitada: fora do múltiplo sobe para o próximo válido,
  /// como no site — o ERP recusa o pedido se sair do passo.
  Future<void> _definirQuantidade(DraftItem item, int digitada) async {
    final passo = item.agrupamentoMinimo;
    final nova = digitada <= passo ? passo : (digitada / passo).ceil() * passo;
    if (nova == item.quantidade) {
      setState(() {});
      return;
    }

    await _alterar(_com(
      itens: _rascunho!.itens
          .map((i) => i.codprod == item.codprod ? i.comQuantidade(nova) : i)
          .toList(),
    ));
  }

  Future<void> _removerItem(DraftItem item) async {
    await _alterar(_com(
      itens: _rascunho!.itens.where((i) => i.codprod != item.codprod).toList(),
    ));
  }

  /// Fecha o rascunho e volta para a lista.
  ///
  /// Cada mexida já grava no banco, então não há o que salvar aqui — o botão
  /// existe porque sair sem um "salvar" deixa dúvida se o pedido ficou
  /// guardado. Grava de novo por garantia e confirma na tela.
  Future<void> _salvarESair() async {
    await _local.salvar(_rascunho!);

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(content: Text('Rascunho salvo no aparelho.')),
      );

    Navigator.of(context).pop(true);
  }

  Future<void> _excluirRascunho() async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Descartar o pedido?'),
        content: const Text('O que foi montado aqui será perdido.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text('Descartar'),
          ),
        ],
      ),
    );

    if (confirmou != true) return;

    await _local.remover(widget.uuid);
    CartSession.instance.soltar(widget.uuid);
    if (mounted) Navigator.of(context).pop(true);
  }

  /// Única parte que precisa de internet: sobe o pedido e confirma no ERP.
  ///
  /// O preço vai como referência — quem precifica de verdade é o ERP, pela
  /// tabela do cliente, na hora de gravar.
  Future<void> _enviar() async {
    final r = _rascunho!;
    if (!await _confereValorMaximo(r) || !mounted) return;

    setState(() {
      _enviando = true;
      _erro = null;
    });

    try {
      final pedido = await _api.create(
        codparc: r.codparc!,
        codvend: r.codvend,
        codemp: r.codemp,
        codtipvenda: r.codtipvenda!,
        vlrfrete: r.frete,
        codparctransp: r.codparctransp,
        codcontatoEntrega: r.codcontatoEntrega,
        nunotaPrincipal: r.nunotaPrincipal,
        aguardaComplemento: r.aguardaComplemento,
        // O texto da caixa manda: a última letra pode não ter sido gravada
        // ainda no rascunho (a gravação espera uma pausa na digitação).
        observacao: _observacao.text,
        uuid: r.uuid,
        revisao: r.revisao,
        itens: r.itens
            .map((i) => SaleItem(
                  codprod: i.codprod,
                  descricao: i.descricao,
                  referencia: i.referencia,
                  quantidade: i.quantidade,
                  valorUnitario: i.valorUnitario,
                  codvol: i.codvol,
                  precoAjustado: i.precoAjustado,
                ))
            .toList(),
      );

      // Na 1008 o confirmar só tira a marca de rascunho: o pedido fica
      // incluído e quem confirma é o ERP. Pix só vem se a API devolver.
      final confirmado = await _api.confirmar(pedido.nunota);

      // Só apaga o local depois de confirmado: se algo falhar no meio, o
      // rascunho continua no aparelho e o vendedor tenta de novo.
      await _local.remover(r.uuid);
      CartSession.instance.soltar(r.uuid);

      if (!mounted) return;
      await _mostrarResultado(pedido);
      final cobranca = confirmado.pix;
      if (cobranca != null && mounted) {
        await Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => PixPage(inicial: cobranca, api: _api),
        ));
      }
      if (mounted) Navigator.of(context).pop(true);
    } on ServerException catch (e) {
      // A recusa do ERP quase sempre é acionável ("informe a conta para
      // agrupamento no cadastro do parceiro"). Mensagem genérica deixaria o
      // vendedor sem saber o que corrigir.
      if (!mounted) return;
      setState(() {
        _enviando = false;
        _erro = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _enviando = false;
        _erro = 'Sem conexão. O pedido continua salvo no aparelho — '
            'envie quando pegar sinal.';
      });
    }
  }

  /// Gera o orçamento no Postgres (API), baixa o PDF e já abre o menu nativo
  /// de compartilhamento para enviar pelo app escolhido (WhatsApp, e-mail...).
  /// Mantém o rascunho no aparelho caso o vendedor queira converter em pedido depois.
  Future<void> _gerarOrcamento() async {
    final r = _rascunho!;
    if (r.codparc == null || r.itens.isEmpty) return;

    setState(() {
      _gerandoOrcamento = true;
      _erro = null;
    });

    try {
      await _local.salvar(r);
      final orcApi = OrcamentoDatasource(restClient: getIt<RestClient>());
      final orc = await orcApi.criar(
        codparc: r.codparc!,
        codemp: r.codemp,
        codtipvenda: r.codtipvenda,
        codparctransp: r.codparctransp,
        codcontatoEntrega: r.codcontatoEntrega,
        ciffob: r.ciffob,
        vlrfrete: r.frete,
        observacao: _observacao.text,
        itens: r.itens
            .map((i) => SaleItem(
                  codprod: i.codprod,
                  descricao: i.descricao,
                  referencia: i.referencia,
                  quantidade: i.quantidade,
                  valorUnitario: i.valorUnitario,
                  codvol: i.codvol,
                  precoAjustado: i.precoAjustado,
                ))
            .toList(),
      );

      await compartilharOrcamentoPdf(
        api: orcApi,
        id: orc.id,
        clienteNome: orc.nomeExibicao,
      );

      if (!mounted) return;
      setState(() => _gerandoOrcamento = false);
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Orçamento #${orc.id} salvo. Consulte na aba Pedidos > Orçamentos.',
            ),
          ),
        );
    } on ServerException catch (e) {
      if (!mounted) return;
      setState(() {
        _gerandoOrcamento = false;
        _erro = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _gerandoOrcamento = false;
        _erro =
            'Sem conexão para gerar o orçamento. O rascunho continua salvo no aparelho.';
      });
    }
  }

  Future<void> _mostrarResultado(SalesOrder pedido) {
    return showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(pedido.bloqueado
            ? 'Pedido gravado, mas retido'
            : 'Pedido ${pedido.nunota} enviado'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nº ${pedido.nunota}  ·  ${_moeda(pedido.valor)}'),
            if (pedido.bloqueado) ...[
              const Gap(12),
              Text(
                'Depende de liberação antes de faturar:',
                style: TextStyle(
                  color: Theme.of(dialog).colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            ...pedido.avisos.map(
              (aviso) => Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(aviso, style: Theme.of(dialog).textTheme.bodySmall),
              ),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialog).pop(),
            child: const Text('Entendi'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = _rascunho;

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        backgroundColor: SoColor.background,
        appBar: SoHeader(
          title: 'Novo pedido',
          showBack: true,
          // O padrão (60) não cabe o botão voltar de 48 + respiros: estoura.
          height: 71,
          mark: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _Selo('RASCUNHO'),
              if (r != null && !_enviando) ...[
                const Gap(6),
                _IconeTopo(
                  icon: Icons.delete_outline_rounded,
                  tooltip: 'Descartar pedido',
                  onPressed: _excluirRascunho,
                ),
              ],
            ],
          ),
        ),
        bottomNavigationBar: r == null ? null : _rodape(r),
        body: r == null
            ? const Center(child: CircularProgressIndicator())
            : _corpo(r),
      ),
    );
  }

  Widget _rodape(DraftOrder r) {
    return _Rodape(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Fica no rodapé, junto do botão: no fim da lista o vendedor não
          // veria a recusa do ERP depois de tocar em Enviar.
          if (_erro != null) ...[
            Text(_erro!, style: _estilo(13, cor: SoColor.danger)),
            const Gap(10),
          ],
          // O frete do cliente (FOB) entra no total; o CIF a Social paga.
          if (r.codparctransp != null || r.frete > 0) ...[
            Row(
              children: [
                Text('Frete (estimado)',
                    style: _estilo(12, cor: SoColor.muted)),
                const Gap(8),
                Expanded(
                  child: Text(
                    _resumoFrete(r.frete, r.ciffob),
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _estilo(12, peso: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const Gap(6),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text('Total do pedido',
                    style: _estilo(13, cor: SoColor.muted)),
              ),
              Text(
                _moeda(r.totalItens + _freteCobrado(r.frete, r.ciffob)),
                style: _estilo(18, peso: FontWeight.w700, espaco: -.3),
              ),
            ],
          ),
          const Gap(10),
          Row(
            children: [
              Expanded(
                child: SoButton(
                  label: 'Salvar',
                  icon: Icons.save_outlined,
                  variant: SoButtonVariant.outline,
                  onPressed:
                      _enviando || _gerandoOrcamento ? null : _salvarESair,
                ),
              ),
              const Gap(10),
              Expanded(
                child: SoButton(
                  label: 'Orçamento',
                  icon: Icons.picture_as_pdf_outlined,
                  variant: SoButtonVariant.outline,
                  loading: _gerandoOrcamento,
                  onPressed: r.codparc != null &&
                          r.itens.isNotEmpty &&
                          !_enviando &&
                          !_gerandoOrcamento
                      ? _gerarOrcamento
                      : null,
                ),
              ),
            ],
          ),
          const Gap(8),
          SoButton(
            label: 'Enviar pedido',
            icon: Icons.send_outlined,
            loading: _enviando,
            onPressed:
                r.podeEnviar && !_enviando && !_gerandoOrcamento ? _enviar : null,
          ),
        ],
      ),
    );
  }

  Widget _corpo(DraftOrder r) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        const SoNotice(
          icon: Icons.cloud_off_outlined,
          text: 'Salvo no aparelho. Monte sem internet — o pedido só vai '
              'para o ERP ao tocar em Enviar.',
        ),
        const Gap(16),
        _Secao(
          rotulo: const SoSectionLabel('Cliente'),
          children: [
            r.codparc == null
                ? _LinhaEscolha(
                    icon: Icons.person_search_outlined,
                    titulo: 'Escolher cliente',
                    subtitulo: 'Código, CNPJ ou razão social',
                    tracejada: true,
                    onTap: _escolherCliente,
                  )
                : _LinhaEscolha(
                    icon: Icons.storefront_outlined,
                    titulo: r.nomeparc ?? 'Cliente ${r.codparc}',
                    subtitulo: 'Cód. ${r.codparc}',
                    acao: 'Trocar',
                    onTap: _escolherCliente,
                  ),
            if (r.codparc != null && _situacao != null)
              _SituacaoDoCliente(situacao: _situacao!),
          ],
        ),
        const Gap(16),
        _Secao(
          rotulo: SoSectionLabel(
            'Itens',
            trailing: Text(
              r.itens.length == 1 ? '1 item' : '${r.itens.length} itens',
              style: _estilo(12, cor: SoColor.muted),
            ),
          ),
          children: r.itens.isEmpty ? [_semItens()] : _comItens(r),
        ),
        const Gap(16),
        _Secao(
          rotulo: const SoSectionLabel('Pagamento e frete'),
          espaco: 14,
          children: [
            _Campo(
              rotulo: 'Forma de pagamento',
              child: _pagamentos.isEmpty
                  ? Text(
                      'Nenhuma forma de pagamento no aparelho.\n'
                      'Baixe o catálogo na aba Produtos enquanto tem internet.',
                      style: _estilo(13, cor: SoColor.warning),
                    )
                  : _CaixaEscolha(
                      valor: r.pagamento,
                      vazio: 'Toque para escolher',
                      selo: _ehPix(r.codtipvenda) ? const _SeloPix() : null,
                      fim: const Icon(Icons.expand_more_rounded,
                          size: 20, color: SoColor.muted),
                      onTap: _escolherPagamento,
                    ),
            ),
            _Campo(
              rotulo: 'Pedido principal',
              child: _CaixaEscolha(
                valor: r.nunotaPrincipal == null
                    ? null
                    : 'Complemento do pedido ${r.nunotaPrincipal}',
                vazio: 'Opcional: informe para lançar complemento',
                onTap: _escolherPrincipal,
                fim: r.nunotaPrincipal == null
                    ? const Icon(Icons.expand_more_rounded,
                        size: 20, color: SoColor.muted)
                    : _IconeTopo(
                        icon: Icons.close_rounded,
                        tooltip: 'Não é complemento',
                        onPressed: () => _alterar(_com(
                          semPrincipal: true,
                          enderecoDoCadastro: true,
                          transportadoraDoCadastro: true,
                        )),
                      ),
              ),
            ),
            if (r.nunotaPrincipal == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 8, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Aguarda complemento (avisa a logística)',
                        style: _estilo(13.5),
                      ),
                    ),
                    Switch.adaptive(
                      value: r.aguardaComplemento,
                      onChanged: (v) => _alterar(_com(aguardaComplemento: v)),
                    ),
                  ],
                ),
              ),
            _Campo(
              rotulo: 'Endereço de entrega',
              child: _CaixaEscolha(
                valor: r.codparc == null
                    ? null
                    : (r.codcontatoEntrega == null
                        ? 'Endereço do cadastro'
                        : [r.enderecoEntrega, r.cidadeEntrega]
                            .whereType<String>()
                            .join('  ·  ')),
                vazio: 'Depois do cliente',
                fim: Icon(
                    r.nunotaPrincipal != null
                        ? Icons.lock_outline_rounded
                        : Icons.expand_more_rounded,
                    size: 20,
                    color: SoColor.muted),
                onTap: _escolherEndereco,
              ),
            ),
            if (r.codcontatoEntrega != null &&
                r.codparctransp == null &&
                r.nunotaPrincipal == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                child: Text(
                  'Entrega em outro endereço: escolha a transportadora '
                  'da cidade para poder enviar.',
                  style: _estilo(12.5, cor: SoColor.warning),
                ),
              ),
            _Campo(
              rotulo: 'Entrega',
              child: _CaixaEscolha(
                valor: r.codparctransp == null
                    ? 'A do cadastro do cliente'
                    : [
                        r.nometransp ?? 'Transportadora ${r.codparctransp}',
                        _valorFrete(r.frete, r.ciffob),
                      ].join('  ·  '),
                vazio: '',
                onTap: _escolherEntrega,
                // Com uma escolhida, o X volta para a do cadastro; sem
                // escolha, a seta diz que dá para ver as opções.
                fim: r.codparctransp == null
                    ? const Icon(Icons.expand_more_rounded,
                        size: 20, color: SoColor.muted)
                    : _IconeTopo(
                        icon: Icons.close_rounded,
                        tooltip: 'Usar a do cadastro do cliente',
                        onPressed: () =>
                            _alterar(_com(transportadoraDoCadastro: true)),
                      ),
              ),
            ),
            _Campo(
              rotulo: 'Observação do pedido (opcional)',
              child: TextField(
                controller: _observacao,
                onChanged: _observacaoMudou,
                minLines: 2,
                maxLines: 5,
                maxLength: 3900,
                textCapitalization: TextCapitalization.sentences,
                style: _estilo(14),
                decoration: _decoracao(
                  hint: 'Ex.: cliente retira, entregar a partir das 14h, '
                      'A/C do comprador...',
                ).copyWith(counterText: ''),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _semItens() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 10, 0, 4),
      child: Column(
        children: [
          Text('Nenhum item ainda.', style: _estilo(13, cor: SoColor.muted)),
          const Gap(10),
          // Solta a largura: o botão fica do tamanho do texto, como no
          // design, em vez de esticar no card — e encolhe se não couber.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: SoButton(
              label: 'Adicionar produtos',
              icon: Icons.add_rounded,
              variant: SoButtonVariant.outline,
              height: 44,
              onPressed: _adicionarProdutos,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _comItens(DraftOrder r) {
    final visiveis = r.itens.where(_passaBusca).toList();

    return [
      TextField(
        onChanged: (v) => setState(() => _buscaItem = v.trim().toLowerCase()),
        style: _estilo(14),
        decoration: _decoracao(hint: 'Buscar item no carrinho').copyWith(
          prefixIcon:
              const Icon(Icons.search_rounded, size: 20, color: SoColor.muted),
        ),
      ),
      if (visiveis.isEmpty)
        Text('Nenhum item com esse nome.',
            style: _estilo(13, cor: SoColor.muted)),
      for (var i = 0; i < visiveis.length; i++) ...[
        if (i > 0) const Divider(height: 1, color: SoColor.border),
        _linhaDoItem(visiveis[i]),
      ],
      const Divider(height: 1, color: SoColor.border),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text('Subtotal dos itens',
                style: _estilo(13, cor: SoColor.muted)),
          ),
          Text(_moeda(r.totalItens), style: _estilo(14, peso: FontWeight.w600)),
        ],
      ),
      SoButton(
        label: 'Adicionar produtos',
        icon: Icons.add_rounded,
        variant: SoButtonVariant.outline,
        height: 44,
        onPressed: _adicionarProdutos,
      ),
    ];
  }

  bool _passaBusca(DraftItem item) {
    if (_buscaItem.isEmpty) return true;
    return item.descricao.toLowerCase().contains(_buscaItem) ||
        item.codprod.toString().contains(_buscaItem) ||
        (item.referencia ?? '').toLowerCase().contains(_buscaItem);
  }

  Widget _linhaDoItem(DraftItem item) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Image.network(
              stockProductImageUrl(item.codprod),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const ColoredBox(
                color: SoColor.offWhite,
                child: Icon(Icons.image_outlined,
                    size: 20, color: SoColor.neutral400),
              ),
            ),
          ),
        ),
        const Gap(12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.descricao,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: _estilo(14, peso: FontWeight.w600),
              ),
              Text(
                [
                  'Cód. ${item.codprod}',
                  if (item.referencia != null) item.referencia!,
                ].join('  ·  '),
                style: _estilo(12, cor: SoColor.muted),
              ),
              const Gap(8),
              Row(
                children: [
                  _Quantidade(
                    quantidade: item.quantidade,
                    onMenos: item.quantidade <= item.agrupamentoMinimo
                        ? null
                        : () => _mudarQuantidade(item, -1),
                    onMais: () => _mudarQuantidade(item, 1),
                    onDigitar: (q) => _definirQuantidade(item, q),
                  ),
                  // Unidade da quantidade: "3 CX" não é "3 PC".
                  if (item.codvol != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: Text(
                        item.codvol!,
                        style: _estilo(12, peso: FontWeight.w600, cor: SoColor.muted),
                      ),
                    ),
                  Expanded(
                    child: Text(
                      _moeda(item.total),
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _estilo(14, peso: FontWeight.w700),
                    ),
                  ),
                  _IconeTopo(
                    icon: Icons.delete_outline_rounded,
                    tooltip: 'Remover item',
                    onPressed: () => _removerItem(item),
                  ),
                ],
              ),
              _linhaDoPreco(item),
            ],
          ),
        ),
      ],
    );
  }

  /// Preço combinado (ou o link para combinar) e o efeito dele.
  Widget _linhaDoPreco(DraftItem item) {
    final efeito = _efeito(item);
    final passou = _passaDoLimite(item);
    final un = item.codvol ?? 'un';

    return InkWell(
      key: ValueKey('ajustar-preco-${item.codprod}'),
      onTap: () => _ajustarPreco(item),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.edit_outlined, size: 14, color: SoColor.muted),
            const Gap(6),
            Expanded(
              child: Text(
                item.precoAjustado == null
                    ? 'Ajustar preço'
                    : [
                        '${_moeda(item.precoAjustado!)}/$un '
                            '(ERP ${_moeda(_referencia(item))})',
                        if (efeito != null) efeito,
                      ].join('  ·  '),
                style: _estilo(12,
                    cor: passou ? SoColor.warning : SoColor.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------- peças visuais da tela

/// Digita o preço unitário combinado, vendo a referência do ERP e o efeito.
/// Devolve `(preco: null)` para voltar ao preço do ERP; nulo = cancelou.
class _AjustePrecoDialog extends StatefulWidget {
  final DraftItem item;
  final double referencia;
  final String? Function(DraftItem) efeito;
  final bool Function(DraftItem) passaDoLimite;

  const _AjustePrecoDialog({
    required this.item,
    required this.referencia,
    required this.efeito,
    required this.passaDoLimite,
  });

  @override
  State<_AjustePrecoDialog> createState() => _AjustePrecoDialogState();
}

class _AjustePrecoDialogState extends State<_AjustePrecoDialog> {
  late final _campo = TextEditingController(
    text: widget.item.precoAjustado == null
        ? ''
        : widget.item.precoAjustado!.toStringAsFixed(2).replaceAll('.', ','),
  );

  @override
  void dispose() {
    _campo.dispose();
    super.dispose();
  }

  /// "5,50", "5.50" ou "1.234,50". Vazio ou inválido = nulo.
  double? get _preco {
    var t = _campo.text.trim();
    if (t.contains(',')) t = t.replaceAll('.', '').replaceAll(',', '.');
    final v = double.tryParse(t);
    if (v == null || v <= 0) return null;
    return (v * 100).roundToDouble() / 100;
  }

  @override
  Widget build(BuildContext context) {
    final preco = _preco;
    final un = widget.item.codvol ?? 'un';
    final simulado = widget.item.comPrecoAjustado(preco);
    final efeito = widget.efeito(simulado);

    return AlertDialog(
      title: const Text('Preço do item'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.item.descricao,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: _estilo(13, peso: FontWeight.w600)),
          const Gap(4),
          Text('Preço do ERP: ${_moeda(widget.referencia)}/$un',
              style: _estilo(12.5, cor: SoColor.muted)),
          const Gap(12),
          TextField(
            controller: _campo,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            style: _estilo(14),
            decoration: _decoracao(hint: 'Vazio = preço do ERP').copyWith(
              prefixText: 'R\$ ',
              suffixText: '/$un',
            ),
          ),
          if (efeito != null) ...[
            const Gap(8),
            Text(
              efeito,
              style: _estilo(12.5,
                  cor: widget.passaDoLimite(simulado)
                      ? SoColor.warning
                      : SoColor.muted),
            ),
          ],
        ],
      ),
      actions: [
        if (widget.item.precoAjustado != null)
          TextButton(
            onPressed: () => Navigator.of(context).pop((preco: null)),
            child: const Text('Preço do ERP'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop((preco: preco)),
          child: const Text('Aplicar'),
        ),
      ],
    );
  }
}

TextStyle _estilo(
  double tamanho, {
  FontWeight peso = FontWeight.w400,
  Color cor = SoColor.ink,
  double espaco = 0,
}) =>
    TextStyle(
      fontFamily: soFontFamily,
      fontSize: tamanho,
      fontWeight: peso,
      color: cor,
      letterSpacing: espaco,
    );

/// Campo do design: borda clara, raio 12, 48px. Explícito em vez de vir do
/// tema porque o tema do app ainda não é o do kit.
InputDecoration _decoracao({String? hint}) {
  OutlineInputBorder borda(Color cor, [double largura = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(SoRadius.sm),
        borderSide: BorderSide(color: cor, width: largura),
      );

  return InputDecoration(
    hintText: hint,
    hintStyle: _estilo(14, cor: SoColor.neutral400),
    filled: true,
    fillColor: SoColor.card,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: borda(SoColor.border),
    enabledBorder: borda(SoColor.border),
    focusedBorder: borda(SoColor.primary, 1.5),
  );
}

/// Card de seção: rótulo em caixa alta e o conteúdo com espaço fixo.
class _Secao extends StatelessWidget {
  final Widget rotulo;
  final List<Widget> children;
  final double espaco;

  const _Secao({
    required this.rotulo,
    required this.children,
    this.espaco = 12,
  });

  @override
  Widget build(BuildContext context) {
    return SoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          rotulo,
          for (final c in children) ...[Gap(espaco), c],
        ],
      ),
    );
  }
}

/// Rótulo acima do campo, como o `<label>` do design.
class _Campo extends StatelessWidget {
  final String rotulo;
  final Widget child;

  const _Campo({required this.rotulo, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(rotulo, style: _estilo(13, peso: FontWeight.w600)),
        const Gap(6),
        child,
      ],
    );
  }
}

/// Campo que abre um seletor (pagamento, transportadora): não se digita.
class _CaixaEscolha extends StatelessWidget {
  final String? valor;
  final String vazio;
  final Widget? selo;
  final Widget fim;
  final VoidCallback onTap;

  const _CaixaEscolha({
    required this.valor,
    required this.vazio,
    this.selo,
    required this.fim,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final raio = BorderRadius.circular(SoRadius.sm);

    return Material(
      color: SoColor.card,
      shape: RoundedRectangleBorder(
        borderRadius: raio,
        side: const BorderSide(color: SoColor.border),
      ),
      child: InkWell(
        borderRadius: raio,
        onTap: onTap,
        child: Container(
          height: 48,
          padding: const EdgeInsets.only(left: 14, right: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  valor ?? vazio,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _estilo(
                    14,
                    cor: valor == null ? SoColor.neutral400 : SoColor.ink,
                  ),
                ),
              ),
              if (selo != null) selo!,
              const Gap(6),
              fim,
            ],
          ),
        ),
      ),
    );
  }
}

/// Linha "Escolher cliente": bolha, título, subtítulo e seta. Tracejada
/// enquanto está vazia; com cliente vira borda cheia e oferece "Trocar".
/// Situação, crédito e cidade do cliente. Bloqueado (situação diferente de
/// NORMAL) ganha o alerta, mas o pedido continua podendo ser enviado.
class _SituacaoDoCliente extends StatelessWidget {
  final SituacaoCliente situacao;

  const _SituacaoDoCliente({required this.situacao});

  @override
  Widget build(BuildContext context) {
    final s = situacao;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (s.bloqueado)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: SoColor.danger.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(SoRadius.sm),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 16, color: SoColor.danger),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      '${s.situacao ?? 'Sem situação'} · cliente bloqueado',
                      style: _estilo(12.5, peso: FontWeight.w700, cor: SoColor.danger),
                    ),
                  ),
                ],
              ),
            )
          else
            Text('Situação: ${s.situacao}', style: _estilo(12.5, cor: SoColor.inkSoft)),
          const Gap(6),
          Text('Crédito: ${_moeda(s.credito)}', style: _estilo(12.5, cor: SoColor.inkSoft)),
          if (s.cidadeUf != null) ...[
            const Gap(2),
            Text(s.cidadeUf!, style: _estilo(12.5, cor: SoColor.inkSoft)),
          ],
        ],
      ),
    );
  }
}

class _LinhaEscolha extends StatelessWidget {
  final IconData icon;
  final String titulo;
  final String? subtitulo;
  final bool tracejada;
  final String? acao;
  final VoidCallback onTap;

  const _LinhaEscolha({
    required this.icon,
    required this.titulo,
    this.subtitulo,
    this.tracejada = false,
    this.acao,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final raio = BorderRadius.circular(SoRadius.sm);

    return CustomPaint(
      painter: tracejada ? const _BordaTracejada() : null,
      child: Material(
        color: Colors.transparent,
        shape: tracejada
            ? RoundedRectangleBorder(borderRadius: raio)
            : RoundedRectangleBorder(
                borderRadius: raio,
                side: const BorderSide(color: SoColor.border),
              ),
        child: InkWell(
          borderRadius: raio,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                SoIconBubble(icon),
                const Gap(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: _estilo(14, peso: FontWeight.w600),
                      ),
                      if (subtitulo != null)
                        Text(subtitulo!,
                            style: _estilo(12, cor: SoColor.muted)),
                    ],
                  ),
                ),
                if (acao != null)
                  Text(acao!,
                      style: _estilo(13,
                          peso: FontWeight.w600, cor: SoColor.primary))
                else
                  const Icon(Icons.chevron_right_rounded,
                      size: 22, color: SoColor.neutral400),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BordaTracejada extends CustomPainter {
  const _BordaTracejada();

  @override
  void paint(Canvas canvas, Size size) {
    final caminho = Path()
      ..addRRect(RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(.5),
        const Radius.circular(SoRadius.sm),
      ));
    final tinta = Paint()
      ..color = SoColor.neutral300
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (final m in caminho.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 7) {
        canvas.drawPath(m.extractPath(d, d + 4), tinta);
      }
    }
  }

  @override
  bool shouldRepaint(_BordaTracejada oldDelegate) => false;
}

/// "RASCUNHO" no topo: cinza, caixa alta espaçada.
class _Selo extends StatelessWidget {
  final String texto;

  const _Selo(this.texto);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: SoColor.background,
        borderRadius: BorderRadius.circular(SoRadius.pill),
      ),
      child: Text(
        texto,
        style:
            _estilo(11, peso: FontWeight.w600, cor: SoColor.muted, espaco: 1),
      ),
    );
  }
}

/// Ícone solto, sem o círculo das ações do `SoHeader` — o design do topo
/// branco mostra a lixeira assim.
class _IconeTopo extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const _IconeTopo({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 36, height: 40),
      icon: Icon(icon, size: 22, color: SoColor.muted),
    );
  }
}

/// − quantidade + numa pill com borda. O número aceita digitação (vale ao
/// confirmar no teclado ou sair do campo) e, no teclado físico, ↑/↓.
class _Quantidade extends StatefulWidget {
  final int quantidade;
  final VoidCallback? onMenos;
  final VoidCallback onMais;
  final ValueChanged<int> onDigitar;

  const _Quantidade({
    required this.quantidade,
    required this.onMenos,
    required this.onMais,
    required this.onDigitar,
  });

  @override
  State<_Quantidade> createState() => _QuantidadeState();
}

class _QuantidadeState extends State<_Quantidade> {
  late final _controller = TextEditingController(text: '${widget.quantidade}');
  final _foco = FocusNode();

  @override
  void initState() {
    super.initState();
    _foco.addListener(() {
      if (_foco.hasFocus) {
        _controller.selection = TextSelection(
          baseOffset: 0,
          extentOffset: _controller.text.length,
        );
      } else {
        _aplicar();
      }
    });
  }

  @override
  void didUpdateWidget(_Quantidade antigo) {
    super.didUpdateWidget(antigo);
    // Mudou por fora (− + ou setas): mostra a nova, mesmo com o campo em foco.
    if (antigo.quantidade != widget.quantidade) {
      _controller.text = '${widget.quantidade}';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _foco.dispose();
    super.dispose();
  }

  void _aplicar() {
    final digitada = int.tryParse(_controller.text.trim());
    if (digitada == null || digitada <= 0) {
      _controller.text = '${widget.quantidade}';
      return;
    }
    if (digitada != widget.quantidade) widget.onDigitar(digitada);
  }

  @override
  Widget build(BuildContext context) {
    Widget botao(IconData icon, String dica, VoidCallback? acao) => IconButton(
          tooltip: dica,
          onPressed: acao,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 34, height: 34),
          style: IconButton.styleFrom(
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: Icon(icon, size: 18),
          color: SoColor.ink,
          disabledColor: SoColor.neutral300,
        );

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: SoColor.border),
        borderRadius: BorderRadius.circular(SoRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          botao(Icons.remove_rounded, 'Diminuir', widget.onMenos),
          SizedBox(
            width: 44,
            child: CallbackShortcuts(
              bindings: {
                const SingleActivator(LogicalKeyboardKey.arrowUp):
                    widget.onMais,
                if (widget.onMenos != null)
                  const SingleActivator(LogicalKeyboardKey.arrowDown):
                      widget.onMenos!,
              },
              child: TextField(
                controller: _controller,
                focusNode: _foco,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textAlign: TextAlign.center,
                style: _estilo(14, peso: FontWeight.w600),
                decoration: const InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 8),
                ),
                onSubmitted: (_) => _foco.unfocus(),
              ),
            ),
          ),
          botao(Icons.add_rounded, 'Aumentar', widget.onMais),
        ],
      ),
    );
  }
}

/// Rodapé branco fixo com borda em cima.
class _Rodape extends StatelessWidget {
  final Widget child;

  const _Rodape({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: SoColor.card,
        border: Border(top: BorderSide(color: SoColor.border)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: child,
        ),
      ),
    );
  }
}

/// Escolha da forma de pagamento com busca.
///
/// São centenas de negociações com nomes quase iguais — "VENDA - 28",
/// "VENDA - 28/42", "VENDA - 28/42/56". Rolar a lista inteira é pior que
/// digitar "28/42". O filtro é em memória: a lista já está no aparelho.
class _PagamentoPicker extends StatefulWidget {
  final List<Negotiation> opcoes;

  const _PagamentoPicker({required this.opcoes});

  @override
  State<_PagamentoPicker> createState() => _PagamentoPickerState();
}

class _PagamentoPickerState extends State<_PagamentoPicker> {
  final _controller = TextEditingController();

  /// Palavras do que foi digitado, sem acento. Cada uma precisa aparecer, em
  /// qualquer ordem: "vista pix" acha "PIX - A VISTA".
  List<String> _palavras = [];

  /// Descrição já normalizada, calculada uma vez: com ~500 opções, refazer a
  /// cada tecla é desperdício.
  late final _buscaveis =
      widget.opcoes.map((n) => _normalizar(n.descricao)).toList();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtradas = _palavras.isEmpty
        ? widget.opcoes
        : [
            for (var i = 0; i < widget.opcoes.length; i++)
              if (_palavras.every(_buscaveis[i].contains)) widget.opcoes[i],
          ];

    return Column(
      children: [
        TextField(
          controller: _controller,
          autofocus: true,
          onChanged: (v) => setState(() => _palavras = _normalizar(v)
              .split(RegExp(r'\s+'))
              .where((w) => w.isNotEmpty)
              .toList()),
          decoration: soInputDecoration(
            hint: 'Digite o prazo ou o nome. Ex.: 28/42, à vista',
          ).copyWith(prefixIcon: const Icon(Icons.search)),
        ),
        const Gap(8),
        Expanded(
          child: filtradas.isEmpty
              ? const Center(child: Text('Nada com esse nome.'))
              : ListView.separated(
                  itemCount: filtradas.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) => ListTile(
                    title: Text(filtradas[i].descricao),
                    // A que o vendedor já usa aparece marcada: no meio de
                    // nomes parecidos, é a dica de qual é a dele.
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (filtradas[i].pix) const _SeloPix(),
                        if (filtradas[i].doVendedor)
                          const Icon(Icons.star, size: 18),
                      ],
                    ),
                    onTap: () => Navigator.of(context).pop(filtradas[i]),
                  ),
                ),
        ),
      ],
    );
  }
}

/// Formas de entrega do cliente, consultadas no ERP a cada abertura.
class _EntregaPicker extends StatefulWidget {
  final SalesDatasource api;
  final int codparc;

  /// Cidade do endereço de entrega; nula = a do cadastro.
  final int? codcid;
  final double total;
  final int? escolhida;

  const _EntregaPicker({
    required this.api,
    required this.codparc,
    this.codcid,
    required this.total,
    this.escolhida,
  });

  @override
  State<_EntregaPicker> createState() => _EntregaPickerState();
}

class _EntregaPickerState extends State<_EntregaPicker> {
  late final Future<List<OpcaoEntrega>> _opcoes =
      widget.api.opcoesEntrega(widget.codparc, widget.total, codcid: widget.codcid);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<OpcaoEntrega>>(
      future: _opcoes,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snap.hasError) {
          return const _AvisoEntrega(
            icon: Icons.cloud_off_outlined,
            texto: 'As opções de entrega precisam de internet. Sem escolha, '
                'vale a transportadora do cadastro do cliente.',
          );
        }

        final opcoes = snap.data!;
        if (opcoes.isEmpty) {
          return const _AvisoEntrega(
            icon: Icons.local_shipping_outlined,
            texto: 'Nenhuma entrega cadastrada para a cidade deste cliente. '
                'Sem escolha, vale a transportadora do cadastro.',
          );
        }

        // A gaveta já põe o conteúdo num Flexible: shrinkWrap deixa a lista
        // curta do tamanho dela e a longa rolando.
        return ListView.separated(
          shrinkWrap: true,
          itemCount: opcoes.length,
          separatorBuilder: (_, __) => const Gap(10),
          itemBuilder: (_, i) => _OpcaoEntregaTile(
            opcao: opcoes[i],
            escolhida: opcoes[i].codparc == widget.escolhida,
            onTap: () => Navigator.of(context).pop(opcoes[i]),
          ),
        );
      },
    );
  }
}

/// Uma forma de entrega: nome, valor do frete e quem paga.
class _OpcaoEntregaTile extends StatelessWidget {
  final OpcaoEntrega opcao;
  final bool escolhida;
  final VoidCallback onTap;

  const _OpcaoEntregaTile({
    required this.opcao,
    required this.escolhida,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final raio = BorderRadius.circular(SoRadius.sm);
    final o = opcao;
    final fob = o.cifFob == 'F';
    final selo = switch (o.cifFob) {
      'C' => const SoBadge(
          label: 'CIF · ${Marca.nome} paga',
          background: Color(0xFFE3F4EA),
          foreground: SoColor.success,
        ),
      'F' => const SoBadge.accent(label: 'FOB · você paga'),
      _ => null,
    };

    return Material(
      color: SoColor.card,
      shape: RoundedRectangleBorder(
        borderRadius: raio,
        side: BorderSide(
          color: escolhida ? SoColor.primary : SoColor.border,
          width: escolhida ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: raio,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              SoIconBubble(
                o.tipo == 'RS'
                    ? Icons.storefront_outlined
                    : Icons.local_shipping_outlined,
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      o.nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: _estilo(14, peso: FontWeight.w600),
                    ),
                    if (o.descricao != null && o.descricao != o.nome)
                      Text(o.descricao!,
                          style: _estilo(12, cor: SoColor.muted)),
                    if (o.padrao || selo != null) ...[
                      const Gap(6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (o.padrao)
                            const SoBadge(
                              label: 'Do cadastro',
                              background: SoColor.ink,
                              foreground: SoColor.onPrimary,
                            ),
                          if (selo != null) selo,
                        ],
                      ),
                    ],
                    if (fob && o.minimoCif > 0) ...[
                      const Gap(4),
                      Text('CIF a partir de ${_moeda(o.minimoCif)}',
                          style: _estilo(12, cor: SoColor.muted)),
                    ],
                  ],
                ),
              ),
              const Gap(8),
              Text(
                _valorFrete(o.vlrfrete, o.cifFob),
                style: _estilo(14, peso: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mensagem da gaveta de entrega quando não há lista para mostrar.
/// Digita o Nº do pedido principal e valida na API antes de aceitar: a
/// recusa (inexistente, de outro cliente, sem "aguarda", faturado) aparece
/// aqui, com a mensagem da API.
class _PrincipalPicker extends StatefulWidget {
  final SalesDatasource api;
  final int codparc;

  const _PrincipalPicker({required this.api, required this.codparc});

  @override
  State<_PrincipalPicker> createState() => _PrincipalPickerState();
}

class _PrincipalPickerState extends State<_PrincipalPicker> {
  final _numero = TextEditingController();
  bool _validando = false;
  String? _erro;

  @override
  void dispose() {
    _numero.dispose();
    super.dispose();
  }

  Future<void> _validar() async {
    final nunota = int.tryParse(_numero.text.trim());
    if (nunota == null) {
      setState(() => _erro = 'Informe o número do pedido principal.');
      return;
    }
    setState(() {
      _validando = true;
      _erro = null;
    });
    try {
      final principal = await widget.api.pedidoPrincipal(nunota, widget.codparc);
      if (mounted) Navigator.of(context).pop(principal);
    } on ServerException catch (e) {
      setState(() => _erro = e.message);
    } catch (_) {
      setState(() => _erro = 'Validar o pedido principal precisa de internet.');
    } finally {
      if (mounted) setState(() => _validando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _numero,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(labelText: 'Nº do pedido principal'),
          onSubmitted: (_) => _validar(),
        ),
        const Gap(10),
        if (_erro != null) ...[
          Text(_erro!, style: _estilo(13, cor: SoColor.danger)),
          const Gap(10),
        ],
        SoButton(
          label: 'Validar',
          loading: _validando,
          onPressed: _validando ? null : _validar,
        ),
      ],
    );
  }
}

/// "Filial Setor Oeste — Rua 5, 2000 · Setor Oeste".
String _rotuloEndereco(EnderecoEntrega e) =>
    [e.descricao, e.linha].where((p) => p != null && p.isNotEmpty).join(' — ');

/// Cidade da entrega (só da UF do cliente) e o endereço nela: um salvo, o do
/// cadastro, ou um novo — que vai para o ERP e fica para os próximos pedidos.
/// Cidade sem endereço do cliente obriga cadastrar antes de seguir.
class _EnderecoPicker extends StatefulWidget {
  final SalesDatasource api;
  final int codparc;
  final int? codcid;
  final int? codcontato;

  const _EnderecoPicker({
    required this.api,
    required this.codparc,
    this.codcid,
    this.codcontato,
  });

  @override
  State<_EnderecoPicker> createState() => _EnderecoPickerState();
}

class _EnderecoPickerState extends State<_EnderecoPicker> {
  late final Future<void> _carga = _carregar();
  List<EnderecoEntrega> _enderecos = [];
  List<CidadeEntrega> _cidades = [];
  int? _cidade;
  bool _cadastrando = false;
  bool _salvando = false;
  String? _erro;

  final _cep = TextEditingController();
  final _numero = TextEditingController();
  final _complemento = TextEditingController();
  final _descricao = TextEditingController();

  Future<void> _carregar() async {
    final enderecos = await widget.api.enderecosEntrega(widget.codparc);
    final cidades = await widget.api.cidadesEntrega(widget.codparc);
    _enderecos = enderecos;
    _cidades = cidades.cidades;
    // Começa na cidade atual da entrega; sem ela, na do cadastro.
    _cidade = widget.codcid ?? enderecos.first.codcid;
  }

  @override
  void dispose() {
    _cep.dispose();
    _numero.dispose();
    _complemento.dispose();
    _descricao.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    setState(() {
      _salvando = true;
      _erro = null;
    });
    try {
      final novo = await widget.api.criarEnderecoEntrega(
        widget.codparc,
        cep: _cep.text.replaceAll(RegExp(r'\D'), ''),
        numero: _numero.text.trim(),
        complemento: _complemento.text.trim(),
        descricao: _descricao.text.trim(),
        codcid: _cidade,
      );
      if (mounted) Navigator.of(context).pop(novo);
    } on ServerException catch (e) {
      setState(() => _erro = e.message);
    } catch (_) {
      setState(() => _erro = 'Cadastrar endereço precisa de internet.');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _carga,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snap.hasError) {
          return const _AvisoEntrega(
            icon: Icons.cloud_off_outlined,
            texto: 'Os endereços do cliente precisam de internet. Sem escolha, '
                'a entrega é no endereço do cadastro.',
          );
        }

        final daCidade =
            _enderecos.where((e) => e.codcid == _cidade).toList();
        final semEndereco = daCidade.isEmpty;

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<int>(
                initialValue: _cidade,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Cidade de entrega'),
                items: [
                  for (final c in _cidades)
                    DropdownMenuItem(value: c.codcid, child: Text(c.nome)),
                ],
                onChanged: (v) => setState(() {
                  _cidade = v;
                  _cadastrando = false;
                  _erro = null;
                }),
              ),
              const Gap(14),
              for (final e in daCidade) ...[
                _EnderecoTile(
                  endereco: e,
                  escolhido: e.codcontato == widget.codcontato,
                  onTap: () => Navigator.of(context).pop(e),
                ),
                const Gap(10),
              ],
              if (semEndereco && !_cadastrando)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    'O cliente não tem endereço nesta cidade. Cadastre um '
                    'para seguir.',
                    style: _estilo(13, cor: SoColor.warning),
                  ),
                ),
              if (_cadastrando || semEndereco)
                ..._formulario()
              else
                SoButton(
                  label: 'Cadastrar endereço nesta cidade',
                  icon: Icons.add_location_alt_outlined,
                  variant: SoButtonVariant.secondary,
                  onPressed: () => setState(() => _cadastrando = true),
                ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _formulario() => [
        TextField(
          controller: _cep,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'CEP',
            helperText: 'Rua, bairro e cidade vêm do CEP',
          ),
        ),
        const Gap(10),
        TextField(
          controller: _numero,
          maxLength: 6,
          decoration: const InputDecoration(labelText: 'Número'),
        ),
        TextField(
          controller: _complemento,
          maxLength: 70,
          decoration: const InputDecoration(labelText: 'Complemento (opcional)'),
        ),
        TextField(
          controller: _descricao,
          maxLength: 40,
          decoration: const InputDecoration(
            labelText: 'Nome do endereço (opcional)',
            hintText: 'Ex.: Filial Centro',
          ),
        ),
        if (_erro != null) ...[
          Text(_erro!, style: _estilo(13, cor: SoColor.danger)),
          const Gap(10),
        ],
        SoButton(
          label: 'Salvar endereço',
          loading: _salvando,
          onPressed: _salvando ? null : _salvar,
        ),
      ];
}

class _EnderecoTile extends StatelessWidget {
  final EnderecoEntrega endereco;
  final bool escolhido;
  final VoidCallback onTap;

  const _EnderecoTile({
    required this.endereco,
    required this.escolhido,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final raio = BorderRadius.circular(SoRadius.sm);
    return Material(
      color: SoColor.card,
      shape: RoundedRectangleBorder(
        borderRadius: raio,
        side: BorderSide(
          color: escolhido ? SoColor.primary : SoColor.border,
          width: escolhido ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: raio,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(endereco.descricao ?? 'Endereço',
                  style: _estilo(14, peso: FontWeight.w700)),
              const Gap(2),
              Text(endereco.linha, style: _estilo(12.5, cor: SoColor.inkSoft)),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvisoEntrega extends StatelessWidget {
  final IconData icon;
  final String texto;

  const _AvisoEntrega({required this.icon, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SoIconBubble(icon),
          const Gap(12),
          Text(texto,
              textAlign: TextAlign.center,
              style: _estilo(14, cor: SoColor.inkSoft)),
        ],
      ),
    );
  }
}

/// Retirada (S/R) é "Sem frete"; CIF/FOB com valor zero é "Grátis".
String _valorFrete(double valor, String? cifFob) {
  if (cifFob == 'S' || cifFob == 'R') return 'Sem frete';
  return valor > 0 ? _moeda(valor) : 'Grátis';
}

/// Parte do frete que o cliente paga e por isso soma no total: FOB, ou
/// rascunho antigo de frete digitado (sem CIF/FOB). CIF a Social paga;
/// retirada não tem frete.
double _freteCobrado(double valor, String? cifFob) =>
    cifFob == 'C' || cifFob == 'S' || cifFob == 'R' ? 0 : valor;

/// Rodapé: valor e quem paga, ex. "R$ 79,95 · por sua conta (FOB)".
String _resumoFrete(double valor, String? cifFob) => switch (cifFob) {
      'F' => '${_valorFrete(valor, cifFob)} · por sua conta (FOB)',
      'C' => '${_valorFrete(valor, cifFob)} · por conta da ${Marca.nome} (CIF)',
      _ => _valorFrete(valor, cifFob),
    };

class _SeloPix extends StatelessWidget {
  const _SeloPix();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        'Pix',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.teal.shade800,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

String _moeda(num valor) => NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
      decimalDigits: 2,
    ).format(valor);

/// "3,05%": trunca em duas casas, como a mensagem da API.
String _pct(double valor) =>
    '${NumberFormat('#,##0.##', 'pt_BR').format((valor * 100).truncate() / 100)}%';

/// Maiúsculas e sem acento, para "à vista" achar "A VISTA".
String _normalizar(String texto) {
  const com = 'ÁÀÃÂÄÉÈÊËÍÌÎÏÓÒÕÔÖÚÙÛÜÇ';
  const sem = 'AAAAAEEEEIIIIOOOOOUUUUC';

  return texto.toUpperCase().split('').map((c) {
    final i = com.indexOf(c);
    return i < 0 ? c : sem[i];
  }).join();
}
