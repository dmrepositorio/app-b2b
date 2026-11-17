// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/modules/customer/data/datasources/customer_b2b_datasource.dart';
import 'package:app_jspecas/modules/customer/utils/customer_format.dart';
import 'package:app_jspecas/modules/stock/data/datasources/catalog_local_datasource.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

/// Escolha de um cliente já cadastrado. Devolve o cliente ou nulo se desistir.
///
/// Abre com a carteira do vendedor e busca em toda a base ao digitar — o
/// cliente pode existir sem estar na carteira de quem está agendando.
class CustomerPicker extends StatefulWidget {
  final int sellerId;

  const CustomerPicker({super.key, required this.sellerId});

  static Future<B2bCustomer?> show(
    BuildContext context, {
    required int sellerId,
  }) {
    return showSoDrawer<B2bCustomer>(
      context: context,
      title: 'Escolher cliente',
      builder: (_) => CustomerPicker(sellerId: sellerId),
    );
  }

  @override
  State<CustomerPicker> createState() => _CustomerPickerState();
}

class _CustomerPickerState extends State<CustomerPicker> {
  late final CustomerB2bDatasource _datasource;
  final _searchController = TextEditingController();

  List<B2bCustomer> _customers = [];
  bool _isLoading = true;
  String? _message;

  /// Ligado quando a lista saiu da carteira baixada, e não da API. Importa
  /// dizer: cliente cadastrado hoje ainda não está aí.
  bool _doAparelho = false;

  /// A busca sai a cada tecla, então espera a digitação parar antes de ir ao
  /// banco/rede — senão "SILVA" dispara cinco buscas.
  Timer? _debounce;

  /// Cresce a cada busca disparada. Duas buscas podem estar no ar ao mesmo
  /// tempo e a antiga voltar por último; o token descarta a atrasada, senão a
  /// lista mostraria o resultado de um termo que o vendedor já apagou.
  int _buscaAtual = 0;

  @override
  void initState() {
    super.initState();
    _datasource = CustomerB2bDatasource(restClient: getIt<RestClient>());
    _run(() => _datasource.bySeller(widget.sellerId));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _search);
  }

  Future<void> _search() async {
    _debounce?.cancel();
    final term = _searchController.text.trim();
    await _run(
      () => term.isEmpty
          ? _datasource.bySeller(widget.sellerId)
          : _datasource.search(term),
      termoLocal: term,
    );
  }

  /// Carteira baixada manda. A regra do app é essa: a internet serve para
  /// puxar a carga de manhã e enviar os pedidos no fim do dia — no meio, tudo
  /// sai do aparelho, que além de funcionar sem sinal responde na hora.
  ///
  /// A rede só entra quando não há carteira baixada.
  Future<void> _run(
    Future<List<B2bCustomer>> Function() fetch, {
    String termoLocal = '',
  }) async {
    final busca = ++_buscaAtual;

    setState(() {
      _isLoading = true;
      _message = null;
    });

    try {
      if (await _temCarteiraLocal()) {
        final achou = await _daCarteiraLocal(termoLocal, busca);
        if (achou || termoLocal.isEmpty) return;

        // A carteira baixada vem com no máximo 5.000 clientes, e o promotor
        // vê todos (38 mil): o que ficou de fora só a API acha. Sem rede,
        // fica o "Nenhum cliente encontrado" do aparelho.
        try {
          final daApi = await fetch();
          if (!_ehAAtual(busca) || daApi.isEmpty) return;
          setState(() {
            _doAparelho = false;
            _customers = daApi;
            _message = null;
          });
        } catch (_) {}
        return;
      }

      final result = await fetch();
      if (!_ehAAtual(busca)) return;
      setState(() {
        _doAparelho = false;
        _customers = result;
        _message = result.isEmpty ? 'Nenhum cliente encontrado.' : null;
      });
    } on ServerException catch (e) {
      if (!_ehAAtual(busca)) return;
      setState(() {
        _customers = [];
        _message = e.message;
      });
    } catch (_) {
      if (!_ehAAtual(busca)) return;
      setState(() {
        _customers = [];
        _message = 'Sem conexão e sem carteira no aparelho.\n'
            'Baixe o catálogo na aba Produtos enquanto tem internet.';
      });
    } finally {
      if (_ehAAtual(busca)) setState(() => _isLoading = false);
    }
  }

  /// Falso quando o vendedor já digitou de novo: o resultado é de um termo
  /// que não está mais na caixa de busca.
  bool _ehAAtual(int busca) => mounted && busca == _buscaAtual;

  Future<bool> _temCarteiraLocal() async {
    try {
      return (await CatalogLocalDatasource().clientes()).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// Verdadeiro quando achou algum cliente no aparelho.
  Future<bool> _daCarteiraLocal(String termo, int busca) async {
    final linhas = await CatalogLocalDatasource().clientes(
      termo: termo.isEmpty ? null : termo,
    );

    if (!_ehAAtual(busca)) return true;
    setState(() {
      _doAparelho = linhas.isNotEmpty;
      _customers = linhas
          .map((l) => B2bCustomer(
                codparc: l['codparc'] as int,
                nome: (l['nome'] as String?) ?? 'Cliente ${l['codparc']}',
                documento: l['documento'] as String?,
              ))
          .toList();
      _message = _customers.isEmpty ? 'Nenhum cliente encontrado.' : null;
    });

    return linhas.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        TextField(
          controller: _searchController,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: _onChanged,
          onSubmitted: (_) => _search(),
          decoration: soInputDecoration(
            hint: 'Código, CNPJ/CPF ou razão social',
          ).copyWith(prefixIcon: const Icon(Icons.search)),
        ),
        if (_isLoading) const LinearProgressIndicator(minHeight: 2),
        if (_doAparelho)
          Container(
            width: double.infinity,
            color: SoColor.warningTint,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Text(
              'Sem conexão · carteira baixada no aparelho',
              style: textTheme.bodySmall?.copyWith(color: SoColor.warning),
            ),
          ),
        Expanded(
          child: _message != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(_message!, textAlign: TextAlign.center),
                  ),
                )
              : ListView.builder(
                  itemCount: _customers.length,
                  itemBuilder: (context, index) {
                    final customer = _customers[index];
                    return ListTile(
                      title: Text(
                        customer.nome,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '#${customer.codparc}'
                        '${customer.documento != null ? ' • ${formatDocument(customer.documento)}' : ''}',
                      ),
                      onTap: () => Navigator.of(context).pop(customer),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
