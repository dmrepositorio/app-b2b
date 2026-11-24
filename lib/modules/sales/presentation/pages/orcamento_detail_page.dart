// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/modules/sales/data/datasources/orcamento_datasource.dart';
import 'package:app_jspecas/modules/sales/presentation/orcamento_pdf_helper.dart';

class OrcamentoDetailPage extends StatefulWidget {
  final int id;

  const OrcamentoDetailPage({super.key, required this.id});

  @override
  State<OrcamentoDetailPage> createState() => _OrcamentoDetailPageState();
}

class _OrcamentoDetailPageState extends State<OrcamentoDetailPage> {
  late final OrcamentoDatasource _api;
  OrcamentoDetalhe? _orcamento;
  String? _erro;
  bool _carregando = true;
  bool _processandoPdf = false;

  @override
  void initState() {
    super.initState();
    _api = OrcamentoDatasource(restClient: getIt<RestClient>());
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final det = await _api.detalhe(widget.id);
      if (!mounted) return;
      setState(() {
        _orcamento = det;
        _carregando = false;
      });
    } on ServerException catch (e) {
      if (!mounted) return;
      setState(() {
        _erro = e.message;
        _carregando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _erro = 'Não foi possível carregar o orçamento.';
        _carregando = false;
      });
    }
  }

  Future<void> _compartilhar() async {
    final o = _orcamento;
    if (o == null || _processandoPdf) return;
    setState(() => _processandoPdf = true);
    try {
      await compartilharOrcamentoPdf(
        api: _api,
        id: o.id,
        clienteNome: o.nomeExibicao,
      );
    } on ServerException catch (e) {
      _aviso(e.message);
    } catch (_) {
      _aviso('Não foi possível compartilhar o PDF.');
    } finally {
      if (mounted) setState(() => _processandoPdf = false);
    }
  }

  Future<void> _abrirPdf() async {
    final o = _orcamento;
    if (o == null || _processandoPdf) return;
    setState(() => _processandoPdf = true);
    try {
      await abrirOrcamentoPdf(api: _api, id: o.id);
    } on ServerException catch (e) {
      _aviso(e.message);
    } catch (_) {
      _aviso('Não foi possível abrir o PDF.');
    } finally {
      if (mounted) setState(() => _processandoPdf = false);
    }
  }

  Future<void> _excluir() async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('Excluir orçamento #${widget.id}?'),
        content: const Text('Esta ação não pode ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmou != true) return;

    try {
      await _api.excluir(widget.id);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ServerException catch (e) {
      _aviso(e.message);
    } catch (_) {
      _aviso('Não foi possível excluir o orçamento.');
    }
  }

  void _aviso(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final o = _orcamento;

    return Scaffold(
      backgroundColor: SoColor.background,
      appBar: SoHeader(
        title: 'Orçamento #${widget.id}',
        showBack: true,
        height: 71,
        mark: o != null
            ? IconButton(
                tooltip: 'Excluir orçamento',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: _processandoPdf ? null : _excluir,
              )
            : null,
      ),
      bottomNavigationBar: o == null
          ? null
          : SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                decoration: const BoxDecoration(
                  color: SoColor.card,
                  border: Border(top: BorderSide(color: SoColor.border)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 10,
                      child: SoButton(
                        label: 'Baixar PDF',
                        icon: Icons.picture_as_pdf_outlined,
                        variant: SoButtonVariant.outline,
                        onPressed: _processandoPdf ? null : _abrirPdf,
                      ),
                    ),
                    const Gap(10),
                    Expanded(
                      flex: 13,
                      child: SoButton(
                        label: 'Compartilhar',
                        icon: Icons.share_outlined,
                        loading: _processandoPdf,
                        onPressed: _processandoPdf ? null : _compartilhar,
                      ),
                    ),
                  ],
                ),
              ),
            ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : _erro != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_erro!,
                            textAlign: TextAlign.center,
                            style: _estilo(14, cor: SoColor.muted)),
                        const Gap(14),
                        SoButton(
                          label: 'Tentar de novo',
                          variant: SoButtonVariant.secondary,
                          onPressed: _carregar,
                        ),
                      ],
                    ),
                  ),
                )
              : _corpo(o!),
    );
  }

  Widget _corpo(OrcamentoDetalhe o) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      children: [
        SoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      o.nomeExibicao,
                      style: _estilo(16, peso: FontWeight.w700),
                    ),
                  ),
                  const Gap(10),
                  const SoBadge(label: 'Orçamento'),
                ],
              ),
              if (o.clienteRazaoSocial != null &&
                  o.clienteRazaoSocial != o.clienteNome) ...[
                const Gap(4),
                Text(o.clienteRazaoSocial!,
                    style: _estilo(12, cor: SoColor.muted)),
              ],
              const Gap(8),
              Text(
                [
                  'Emitido em ${_dataHora(o.createdAt)}',
                  'Cód. ${o.codparc}',
                  if (o.clienteCnpj != null && o.clienteCnpj!.isNotEmpty)
                    'CNPJ ${o.clienteCnpj}',
                ].join(' · '),
                style: _estilo(12, cor: SoColor.muted),
              ),
              if (o.prazoVenda != null) ...[
                const Gap(8),
                _linhaInfo('Prazo', o.prazoVenda!),
              ],
              if (o.cidadeEntrega != null) _linhaInfo('Entrega', o.cidadeEntrega!),
              if (o.transportadora != null)
                _linhaInfo('Transportadora', o.transportadora!),
              if (o.tipoFrete != null) _linhaInfo('Tipo de frete', o.tipoFrete!),
              if (o.observacao != null && o.observacao!.isNotEmpty) ...[
                const Gap(6),
                _linhaInfo('Observação', o.observacao!),
              ],
            ],
          ),
        ),
        const Gap(14),
        SoCard(
          child: Column(
            children: [
              _linhaValor('Itens (${o.totalItens} · ${o.totalPecas} pç)',
                  _moeda(o.valorProdutos)),
              if (o.valorDesconto > 0) ...[
                const Gap(4),
                _linhaValor('Desconto', '- ${_moeda(o.valorDesconto)}',
                    cor: SoColor.success),
              ],
              if (o.valorFrete > 0) ...[
                const Gap(4),
                _linhaValor('Frete', _moeda(o.valorFrete)),
              ],
              const Divider(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total do orçamento',
                      style: _estilo(14, peso: FontWeight.w700)),
                  Text(
                    _moeda(o.valorTotal),
                    style: _estilo(18, peso: FontWeight.w800, cor: SoColor.primary),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Gap(16),
        SoSectionLabel(
          'Itens',
          trailing: Text(
            o.itens.length == 1 ? '1 item' : '${o.itens.length} itens',
            style: _estilo(12, cor: SoColor.muted),
          ),
        ),
        const Gap(8),
        ...o.itens.map(
          (it) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          '${it.codprod} · ${it.descricaoResumida}',
                          style: _estilo(13.5, peso: FontWeight.w700),
                        ),
                      ),
                      const Gap(8),
                      Text(
                        _moeda(it.valorTotal),
                        style: _estilo(14,
                            peso: FontWeight.w800, cor: SoColor.primary),
                      ),
                    ],
                  ),
                  if (it.marca != null || it.codigoCatalogo != null) ...[
                    const Gap(3),
                    Text(
                      [
                        if (it.marca != null) it.marca!,
                        if (it.codigoCatalogo != null) it.codigoCatalogo!,
                      ].join(' · '),
                      style: _estilo(11.5, cor: SoColor.muted),
                    ),
                  ],
                  if (it.descricaoComplementar != null &&
                      it.descricaoComplementar!.isNotEmpty) ...[
                    const Gap(3),
                    Text(
                      it.descricaoComplementar!,
                      style: _estilo(11, cor: SoColor.muted),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const Gap(6),
                  Text(
                    it.valorDesconto > 0
                        ? '${it.quantidade} ${it.unidade} × ${_moeda(it.valorComDesconto)} '
                            '(de ${_moeda(it.valorUnitario)})'
                        : '${it.quantidade} ${it.unidade} × ${_moeda(it.valorComDesconto)}',
                    style: _estilo(12, peso: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _linhaInfo(String rotulo, String valor) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: RichText(
        text: TextSpan(
          style: _estilo(12.5, cor: SoColor.ink),
          children: [
            TextSpan(
              text: '$rotulo: ',
              style: _estilo(12.5, peso: FontWeight.w600, cor: SoColor.muted),
            ),
            TextSpan(text: valor),
          ],
        ),
      ),
    );
  }

  Widget _linhaValor(String rotulo, String valor, {Color? cor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(rotulo, style: _estilo(13, cor: SoColor.muted)),
        Text(valor,
            style: _estilo(13, peso: FontWeight.w600, cor: cor ?? SoColor.ink)),
      ],
    );
  }
}

TextStyle _estilo(
  double tamanho, {
  FontWeight peso = FontWeight.w400,
  Color cor = SoColor.ink,
}) =>
    TextStyle(
      fontFamily: soFontFamily,
      fontSize: tamanho,
      fontWeight: peso,
      color: cor,
    );

String _moeda(num valor) => NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
      decimalDigits: 2,
    ).format(valor);

String _dataHora(DateTime data) {
  final d = data.day.toString().padLeft(2, '0');
  final m = data.month.toString().padLeft(2, '0');
  final h = data.hour.toString().padLeft(2, '0');
  final min = data.minute.toString().padLeft(2, '0');
  return '$d/$m/${data.year} $h:$min';
}
