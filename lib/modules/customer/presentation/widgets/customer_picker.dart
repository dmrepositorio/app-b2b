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
  static const _pageSize = 50;

  /// Teto de espera pela API quando há carteira baixada para cair.
  static const _esperaComCarteira = Duration(seconds: 10);

  late final CustomerB2bDatasource _datasource;
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  List<B2bCustomer> _customers = [];
  int _page = 1;
  int _totalPages = 1;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _message;

  /// Ligado quando a lista saiu da carteira baixada (fallback sem rede).
  bool _doAparelho = false;

  /// A busca sai a cada tecla, então espera a digitação parar antes de ir ao
  /// banco/rede — senão "SILVA" dispara cinco buscas.
  Timer? _debounce;

  /// Cresce a cada busca disparada. Duas buscas podem estar no ar ao mesmo
  /// tempo e a antiga voltar por último; o token descarta a atrasada, senão a
  /// lista mostraria o resultado de um termo que o vendedor já apagou.
  int _buscaAtual = 0;

  bool get _hasMore => !_doAparelho && _page < _totalPages;

  @override
  void initState() {
    super.initState();
    _datasource = CustomerB2bDatasource(restClient: getIt<RestClient>());
    _scrollController.addListener(_onScroll);
    _carregar(reset: true);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_hasMore || _isLoading || _isLoadingMore) return;
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 250) {
      _carregar(reset: false);
    }
  }

  void _onChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _search);
  }

  Future<void> _search() async {
    _debounce?.cancel();
    await _carregar(reset: true);
  }

  /// Consulta a API paginada (`GET /customers/lista`) para alcançar todos os
  /// clientes disponíveis ao vendedor/promotor; sem conexão, cai para a
  /// carteira própria baixada no aparelho.
  Future<void> _carregar({required bool reset}) async {
    final busca = ++_buscaAtual;
    final term = _searchController.text.trim();
    final nextPage = reset ? 1 : _page + 1;

    setState(() {
      if (reset) {
        _isLoading = true;
        _isLoadingMore = false;
        _message = null;
      } else {
        _isLoadingMore = true;
      }
    });

    try {
      // Com carteira baixada, não espera os 60 s do Dio para concluir que
      // está sem sinal: passou do teto, usa a carteira do aparelho.
      final temCarteira = reset && await _temCarteiraLocal();
      if (!_ehAAtual(busca)) return;
      final pedido = _datasource.list(
        search: term.isEmpty ? null : term,
        ativo: 'S',
        pagina: nextPage,
        limit: _pageSize,
      );
      final result =
          temCarteira ? await pedido.timeout(_esperaComCarteira) : await pedido;
      if (!_ehAAtual(busca)) return;
      setState(() {
        _doAparelho = false;
        _customers = reset ? result.items : [..._customers, ...result.items];
        _page = result.pagina;
        _totalPages = result.totalPaginas;
        _message = _customers.isEmpty ? 'Nenhum cliente encontrado.' : null;
      });
    } on ServerException catch (e) {
      if (!_ehAAtual(busca)) return;
      // O RestClient transforma falta de rede (sem resposta) em
      // ServerException com statusCode 0: é offline, não erro do servidor.
      if (e.statusCode == 0) {
        if (reset) await _semRede(term, busca);
        return;
      }
      if (reset) {
        setState(() {
          _doAparelho = false;
          _customers = [];
          _page = 1;
          _totalPages = 1;
          _message = e.message;
        });
      }
    } catch (_) {
      if (!_ehAAtual(busca)) return;
      if (reset) await _semRede(term, busca);
    } finally {
      if (_ehAAtual(busca)) {
        setState(() {
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    }
  }

  /// Sem rede: lista a carteira baixada ou orienta a baixar.
  Future<void> _semRede(String term, int busca) async {
    if (await _temCarteiraLocal()) {
      await _daCarteiraLocal(term, busca);
      return;
    }
    if (!_ehAAtual(busca)) return;
    setState(() {
      _doAparelho = false;
      _customers = [];
      _page = 1;
      _totalPages = 1;
      _message = 'Sem conexão e sem carteira no aparelho.\n'
          'Baixe o catálogo na aba Produtos enquanto tem internet.';
    });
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

  /// Fallback offline usando a carteira própria baixada no SQLite.
  Future<void> _daCarteiraLocal(String termo, int busca) async {
    final linhas = await CatalogLocalDatasource().clientes(
      termo: termo.isEmpty ? null : termo,
    );

    if (!_ehAAtual(busca)) return;
    setState(() {
      _doAparelho = true;
      _page = 1;
      _totalPages = 1;
      _customers = linhas
          .map((l) => B2bCustomer(
                codparc: l['codparc'] as int,
                nome: (l['nome'] as String?) ?? 'Cliente ${l['codparc']}',
                documento: l['documento'] as String?,
              ))
          .toList();
      _message = _customers.isEmpty ? 'Nenhum cliente encontrado.' : null;
    });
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
            hint: 'Nome/Razão Social, CPF/CNPJ ou cidade',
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
                  controller: _scrollController,
                  itemCount: _customers.length + (_isLoadingMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= _customers.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      );
                    }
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
