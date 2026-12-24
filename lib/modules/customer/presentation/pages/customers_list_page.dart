// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:gap/gap.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/routes/so_route_chrome.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/modules/customer/data/datasources/customer_b2b_datasource.dart';
import 'package:app_jspecas/modules/customer/presentation/pages/customer_detail_page.dart';
import 'package:app_jspecas/modules/customer/presentation/pages/customer_form_page.dart';
import 'package:app_jspecas/modules/customer/utils/customer_format.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:jslabs_theme/themes/theme.dart';

enum _CustomerFilter { todos, ativos, inativos, pj, pf, comEmail }

enum _CustomerSort { nomeAz, nomeZa, codigo }

class CustomersListPage extends StatefulWidget {
  /// Quando nulo, vem do vendedor logado.
  final int? sellerId;

  /// Esconde o FAB interno — o shell do dashboard desenha o botão acima da navbar.
  final bool embeddedInSellerShell;

  /// Dispara recarga da lista quando o shell cria/edita um cliente.
  final ValueListenable<int>? reloadSignal;

  const CustomersListPage({
    super.key,
    this.sellerId,
    this.embeddedInSellerShell = false,
    this.reloadSignal,
  });

  @override
  State<CustomersListPage> createState() => _CustomersListPageState();
}

class _CustomersListPageState extends State<CustomersListPage> {
  static const _pageSize = 50;

  late final CustomerB2bDatasource _datasource;
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  List<B2bCustomer> _customers = [];
  int _total = 0;
  int _page = 1;
  int _totalPages = 1;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _message;
  _CustomerFilter _filter = _CustomerFilter.todos;
  _CustomerSort _sort = _CustomerSort.nomeAz;
  bool _searchingApi = false;
  Timer? _debounce;
  int _requestToken = 0;

  bool get _hasMore => _page < _totalPages;

  @override
  void initState() {
    super.initState();
    _datasource = CustomerB2bDatasource(restClient: getIt<RestClient>());
    _scrollController.addListener(_onScroll);
    widget.reloadSignal?.addListener(_onExternalReload);
    _loadPage(reset: true);
  }

  void _onExternalReload() {
    if (!mounted) return;
    _debounce?.cancel();
    _searchController.clear();
    _loadPage(reset: true);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    widget.reloadSignal?.removeListener(_onExternalReload);
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_hasMore || _isLoading || _isLoadingMore) return;
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 300) {
      _loadPage(reset: false);
    }
  }

  void _onSearchChanged(String text) {
    _debounce?.cancel();
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      if (_searchingApi) _loadPage(reset: true);
      return;
    }
    if (trimmed.length == 1 && !RegExp(r'^\d$').hasMatch(trimmed)) return;
    _debounce = Timer(
      const Duration(milliseconds: 350),
      () => _loadPage(reset: true),
    );
  }

  String get _ativoParam => switch (_filter) {
        _CustomerFilter.ativos => 'S',
        _CustomerFilter.inativos => 'N',
        _ => 'todos',
      };

  String? get _tipoParam => switch (_filter) {
        _CustomerFilter.pj => 'J',
        _CustomerFilter.pf => 'F',
        _ => null,
      };

  String get _ordemParam => switch (_sort) {
        _CustomerSort.nomeAz => 'az',
        _CustomerSort.nomeZa => 'za',
        _CustomerSort.codigo => 'cod',
      };

  Future<void> _loadPage({required bool reset}) async {
    _debounce?.cancel();
    final codvend =
        widget.sellerId ?? getIt<MenuCubit>().user?.sellerId?.toInt();
    if (codvend == null) {
      setState(() => _message = 'Faça login novamente para ver sua carteira.');
      return;
    }

    final nextPage = reset ? 1 : _page + 1;
    final term = _searchController.text.trim();
    final token = ++_requestToken;

    setState(() {
      _searchingApi = term.isNotEmpty;
      if (reset) {
        _isLoading = true;
        _isLoadingMore = false;
        _message = null;
      } else {
        _isLoadingMore = true;
      }
    });

    try {
      final result = await _datasource.list(
        search: term.isEmpty ? null : term,
        ativo: _ativoParam,
        tipo: _tipoParam,
        comEmail: _filter == _CustomerFilter.comEmail,
        ordem: _ordemParam,
        pagina: nextPage,
        limit: _pageSize,
      );
      if (!mounted || token != _requestToken) return;
      setState(() {
        _customers = reset ? result.items : [..._customers, ...result.items];
        _total = result.total;
        _page = result.pagina;
        _totalPages = result.totalPaginas;
        _message = _customers.isEmpty && _filter == _CustomerFilter.todos
            ? 'Nenhum cliente encontrado.'
            : null;
      });
    } on ServerException catch (e) {
      if (!mounted || token != _requestToken) return;
      if (reset) {
        setState(() {
          _customers = [];
          _total = 0;
          _page = 1;
          _totalPages = 1;
          _message = e.message;
        });
      }
    } catch (_) {
      if (!mounted || token != _requestToken) return;
      if (reset) {
        setState(() {
          _customers = [];
          _total = 0;
          _page = 1;
          _totalPages = 1;
          _message = 'Não foi possível carregar os clientes.';
        });
      }
    } finally {
      if (mounted && token == _requestToken) {
        setState(() {
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    }
  }

  Future<void> _search() => _loadPage(reset: true);

  Future<void> _openCustomer(B2bCustomer customer) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CustomerDetailPage(codparc: customer.codparc),
      ),
    );

    if (changed == true) await _loadPage(reset: true);
  }

  Future<void> _openForm() async {
    final created = await Navigator.of(context).push<B2bCustomer>(
      MaterialPageRoute(builder: (_) => const CustomerFormPage()),
    );
    if (created != null) {
      _searchController.clear();
      await _loadPage(reset: true);
    }
  }

  Future<void> _pickSort() async {
    final picked = await showModalBottomSheet<_CustomerSort>(
      context: context,
      showDragHandle: true,
      backgroundColor: MaterialTheme.pageBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text(
                'Ordenar por',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            for (final option in _CustomerSort.values)
              ListTile(
                title: Text(_sortLabel(option)),
                trailing: _sort == option
                    ? const Icon(Icons.check_rounded,
                        color: MaterialTheme.brandOrange)
                    : null,
                onTap: () => Navigator.pop(context, option),
              ),
            const Gap(8),
          ],
        ),
      ),
    );

    if (picked != null && picked != _sort) {
      setState(() => _sort = picked);
      await _loadPage(reset: true);
    }
  }

  void _selectFilter(_CustomerFilter filter) {
    if (_filter == filter) return;
    setState(() => _filter = filter);
    _loadPage(reset: true);
  }

  String _sortLabel(_CustomerSort sort) => switch (sort) {
        _CustomerSort.nomeAz => 'Nome (A → Z)',
        _CustomerSort.nomeZa => 'Nome (Z → A)',
        _CustomerSort.codigo => 'Código do cliente',
      };

  String _filterLabel(_CustomerFilter filter) => switch (filter) {
        _CustomerFilter.todos => 'Todos',
        _CustomerFilter.ativos => 'Ativos',
        _CustomerFilter.inativos => 'Inativos',
        _CustomerFilter.pj => 'PJ',
        _CustomerFilter.pf => 'PF',
        _CustomerFilter.comEmail => 'Com e-mail',
      };

  String _formatCount(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  /// Total real na carteira ou encontrados na busca.
  String? _subtitle() {
    if (_total == 0) return null;
    final formatted = _formatCount(_total);
    if (_searchingApi) {
      return _total == 1 ? '1 encontrado' : '$formatted encontrados';
    }
    return '$formatted na carteira';
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = widget.embeddedInSellerShell
        ? SellerShellInsets.contentBreathing
        : SellerShellInsets.of(context).contentBottomPadding(hasFab: true);

    final spec = soChromeFor(name: 'customersList');
    // Na aba do shell não há voltar; na rota avulsa, só se houver para onde.
    final showBack = Navigator.canPop(context) &&
        (widget.embeddedInSellerShell || spec.showBack);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: SoColor.background,
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        floatingActionButton: widget.embeddedInSellerShell
            ? null
            : Padding(
                padding:
                    EdgeInsets.only(bottom: sellerNavFabBottomInset(context)),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: SoColor.primary.withValues(alpha: .4),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: FloatingActionButton(
                    heroTag: 'customers-add',
                    backgroundColor: SoColor.primary,
                    foregroundColor: SoColor.onPrimary,
                    elevation: 0,
                    highlightElevation: 0,
                    shape: const CircleBorder(),
                    onPressed: _openForm,
                    tooltip: 'Adicionar cliente',
                    child: const Icon(Icons.person_add_alt_rounded, size: 28),
                  ),
                ),
              ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _DarkTop(
              title: spec.title,
              subtitle: _subtitle(),
              showBack: showBack,
              onBack: () {
                if (Navigator.canPop(context)) Navigator.of(context).pop();
              },
              onSort: _pickSort,
              search: SoSearchField(
                controller: _searchController,
                hint: 'Nome/Razão Social, CPF/CNPJ ou cidade',
                onSubmitted: (_) => _search(),
                onSearch: _search,
                onChanged: _onSearchChanged,
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  for (final filter in _CustomerFilter.values) ...[
                    if (filter != _CustomerFilter.values.first) const Gap(8),
                    SoPill(
                      label: _filterLabel(filter),
                      active: _filter == filter,
                      onTap: () => _selectFilter(filter),
                    ),
                  ],
                ],
              ),
            ),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: LinearProgressIndicator(
                  minHeight: 2,
                  color: SoColor.primary,
                  backgroundColor: SoColor.primaryTint,
                ),
              ),
            Expanded(
              child: _message != null
                  ? _EmptyState(
                      message: _message!,
                      onAdd: _openForm,
                    )
                  : _customers.isEmpty && !_isLoading
                      ? _EmptyState(
                          message: 'Nenhum cliente com esse filtro.',
                          onAdd: _filter != _CustomerFilter.todos
                              ? () => _selectFilter(_CustomerFilter.todos)
                              : null,
                          actionLabel: _filter != _CustomerFilter.todos
                              ? 'Limpar filtros'
                              : null,
                        )
                      : RefreshIndicator(
                          color: SoColor.primary,
                          onRefresh: () => _loadPage(reset: true),
                          child: ListView.separated(
                            controller: _scrollController,
                            padding: EdgeInsets.fromLTRB(20, 14, 20, bottomPad),
                            itemCount:
                                _customers.length + (_isLoadingMore ? 1 : 0),
                            separatorBuilder: (_, __) => const Gap(10),
                            itemBuilder: (context, index) {
                              if (index >= _customers.length) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  child: Center(
                                    child: SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: SoColor.primary,
                                      ),
                                    ),
                                  ),
                                );
                              }
                              final customer = _customers[index];
                              return _CustomerTile(
                                customer: customer,
                                onTap: () => _openCustomer(customer),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Faixa escura do topo: título, contagem, ordenar e a busca.
///
/// Fica no corpo, e não no `appBar`, porque a altura varia com o subtítulo
/// e a fonte — um `preferredSize` fixo cortava o conteúdo.
class _DarkTop extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool showBack;
  final VoidCallback onBack;
  final VoidCallback onSort;
  final Widget search;

  const _DarkTop({
    required this.title,
    required this.subtitle,
    required this.showBack,
    required this.onBack,
    required this.onSort,
    required this.search,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: SoColor.dark,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (showBack) ...[
                    _RoundAction(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Voltar',
                      onTap: onBack,
                    ),
                    const Gap(12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: soFontFamily,
                            color: SoColor.onPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -.3,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const Gap(2),
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: soFontFamily,
                              color: SoColor.neutral400,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Gap(12),
                  _RoundAction(
                    icon: Icons.swap_vert_rounded,
                    tooltip: 'Ordenar',
                    onTap: onSort,
                  ),
                ],
              ),
              const Gap(16),
              search,
            ],
          ),
        ),
      ),
    );
  }
}

/// Botão em círculo vazado sobre o topo escuro.
class _RoundAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _RoundAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(
          side: BorderSide(color: Color(0x2EFFFFFF)),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, size: 20, color: SoColor.onPrimary),
          ),
        ),
      ),
    );
  }
}

class _CustomerTile extends StatelessWidget {
  final B2bCustomer customer;
  final VoidCallback onTap;

  const _CustomerTile({required this.customer, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final nome = customer.nome.trim();
    final initial = nome.isEmpty ? '?' : nome[0].toUpperCase();
    final email = customer.email?.trim() ?? '';
    final telefone = customer.telefone?.trim() ?? '';
    const secondary = TextStyle(
      fontFamily: soFontFamily,
      fontSize: 12,
      color: SoColor.muted,
    );

    return SoCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: customer.ativo ? SoColor.primaryTint : SoColor.background,
            ),
            child: Text(
              initial,
              style: TextStyle(
                fontFamily: soFontFamily,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: customer.ativo ? SoColor.primary : SoColor.muted,
              ),
            ),
          ),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer.nome,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: soFontFamily,
                    fontSize: 15,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    color: SoColor.ink,
                  ),
                ),
                const Gap(4),
                Text(
                  '#${customer.codparc}'
                  '${customer.documento != null ? ' · ${formatDocument(customer.documento)}' : ''}',
                  style: secondary,
                ),
                if (email.isNotEmpty) ...[
                  const Gap(4),
                  Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: secondary,
                  ),
                ],
                const Gap(8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    customer.ativo
                        ? const _Tag(
                            label: 'Ativo',
                            background: SoColor.primaryTint,
                            foreground: SoColor.primary,
                          )
                        : const _Tag(
                            label: 'Inativo',
                            background: SoColor.background,
                            foreground: SoColor.muted,
                          ),
                    if (customer.tipoPessoa == 'J' ||
                        customer.tipoPessoa == 'F')
                      _Tag(
                        label: customer.tipoPessoa == 'J' ? 'PJ' : 'PF',
                        background: SoColor.background,
                        foreground: SoColor.inkSoft,
                      ),
                    if (telefone.isNotEmpty)
                      _Tag(
                        label: telefone,
                        foreground: SoColor.inkSoft,
                        outlined: true,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const Gap(8),
          const Icon(
            Icons.chevron_right_rounded,
            size: 22,
            color: SoColor.neutral400,
          ),
        ],
      ),
    );
  }
}

/// Selo do card: cheio (Ativo/PJ) ou vazado (telefone).
class _Tag extends StatelessWidget {
  final String label;
  final Color? background;
  final Color foreground;
  final bool outlined;

  const _Tag({
    required this.label,
    this.background,
    required this.foreground,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9, vertical: outlined ? 3 : 4),
      decoration: BoxDecoration(
        color: outlined ? null : background,
        borderRadius: BorderRadius.circular(SoRadius.pill),
        border: outlined ? Border.all(color: SoColor.border) : null,
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: soFontFamily,
          fontSize: 11,
          fontWeight: outlined ? FontWeight.w500 : FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  final VoidCallback? onAdd;
  final String? actionLabel;

  const _EmptyState({
    required this.message,
    this.onAdd,
    this.actionLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.people_outline,
              size: 48,
              color: MaterialTheme.neutral400,
            ),
            const Gap(12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: MaterialTheme.neutral600),
            ),
            if (onAdd != null) ...[
              const Gap(20),
              FilledButton.icon(
                onPressed: onAdd,
                style: FilledButton.styleFrom(
                  backgroundColor: MaterialTheme.brandOrange,
                  foregroundColor: Colors.white,
                ),
                icon: Icon(
                  actionLabel == 'Limpar filtros'
                      ? Icons.filter_alt_off_rounded
                      : Icons.person_add_alt_1_rounded,
                ),
                label: Text(actionLabel ?? 'Adicionar cliente'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
