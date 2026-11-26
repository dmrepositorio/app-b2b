// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/modules/customer/data/datasources/customer_b2b_datasource.dart';
import 'package:app_jspecas/modules/customer/presentation/pages/customer_form_page.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/checkin_sheet.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/checkout_sheet.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/customer/utils/customer_format.dart';
import 'package:app_jspecas/modules/sales/presentation/pedido_do_cliente.dart';

/// Abre o cliente da lista. Recarrega pelo código porque a lista traz só o
/// endereço por chave — os nomes de rua/bairro/cidade só vêm no detalhe.
class CustomerDetailPage extends StatefulWidget {
  final int codparc;

  const CustomerDetailPage({super.key, required this.codparc});

  @override
  State<CustomerDetailPage> createState() => _CustomerDetailPageState();
}

class _CustomerDetailPageState extends State<CustomerDetailPage> {
  late final CustomerB2bDatasource _datasource;

  B2bCustomer? _customer;
  bool _isLoading = true;
  String? _message;

  @override
  void initState() {
    super.initState();
    _datasource = CustomerB2bDatasource(restClient: getIt<RestClient>());
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _message = null;
    });

    try {
      final customer = await _datasource.byId(widget.codparc);
      if (!mounted) return;
      setState(() => _customer = customer);
    } on ServerException catch (e) {
      if (!mounted) return;
      setState(() => _message = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _message = 'Não foi possível carregar o cliente.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _edit() async {
    final saved = await Navigator.of(context).push<B2bCustomer>(
      MaterialPageRoute(
        builder: (_) => CustomerFormPage(customer: _customer),
      ),
    );

    if (saved != null) await _load();
  }

  Future<void> _checkin() async {
    final customer = _customer;
    if (customer == null) return;

    final codvend = getIt<MenuCubit>().user?.sellerId?.toInt();
    if (codvend == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sessão sem código de vendedor para registrar visita.'),
        ),
      );
      return;
    }

    final ok = await CheckinSheet.mostrar(
      context,
      codparc: customer.codparc,
      codvend: codvend,
      nomeCliente: customer.nome,
    );

    if (ok != true || !mounted) return;

    // Visita registrada: já abre o pedido deste cliente.
    await abrirPedidoDoCliente(
      context,
      codparc: customer.codparc,
      nome: customer.nome,
      codvend: codvend,
    );

    if (mounted) await _load();
  }

  Future<void> _checkout() async {
    final customer = _customer;
    if (customer == null) return;

    final codvend = getIt<MenuCubit>().user?.sellerId?.toInt();
    if (codvend == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sessão sem código de vendedor para registrar check-out.'),
        ),
      );
      return;
    }

    final end = customer.endereco;
    final cidade = end?.cidade == null
        ? null
        : end?.uf == null
            ? end!.cidade
            : '${end!.cidade}/${end.uf}';

    await CheckoutSheet.mostrar(
      context,
      codparc: customer.codparc,
      codvend: codvend,
      nomeCliente: customer.nome,
      documentoCliente: customer.documento,
      cidadeCliente: cidade,
    );
  }

  @override
  Widget build(BuildContext context) {
    final customer = _customer;
    final showBack = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: SoColor.background,
      appBar: SoHeader(
        title: 'Cliente',
        showBack: showBack,
        onBack: () => Navigator.of(context).pop(),
        // Sem voltar, a altura calculada usa os 26 do título e ignora os 40
        // do botão Editar: estoura. Com voltar, os 48 do botão já cobrem.
        height: showBack ? null : 64,
        actions: [
          if (customer != null)
            SoHeaderAction(
              id: 'edit',
              icon: Icons.edit_outlined,
              label: 'Editar',
              onTap: _edit,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: _message != null
                  ? _Message(text: _message!)
                  : customer == null
                      ? const _Message(text: 'Cliente não encontrado.')
                      : _Content(customer: customer),
            ),
      bottomNavigationBar: customer == null
          ? null
          : _Rodape(
              child: Row(
                children: [
                  Expanded(
                    child: SoButton(
                      label: 'Check-out',
                      icon: Icons.logout_rounded,
                      variant: SoButtonVariant.outline,
                      onPressed: _checkout,
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: SoButton(
                      label: 'Check-in',
                      icon: Icons.location_on_outlined,
                      onPressed: _checkin,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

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

class _Content extends StatelessWidget {
  final B2bCustomer customer;

  const _Content({required this.customer});

  @override
  Widget build(BuildContext context) {
    final endereco = customer.endereco;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text(
          customer.nome,
          style: const TextStyle(
            fontFamily: soFontFamily,
            fontSize: 20,
            height: 1.3,
            fontWeight: FontWeight.w700,
            letterSpacing: -.3,
            color: SoColor.ink,
          ),
        ),
        const Gap(6),
        Row(
          children: [
            Text(
              '#${customer.codparc}',
              style: const TextStyle(
                fontFamily: soFontFamily,
                fontSize: 12,
                color: SoColor.muted,
              ),
            ),
            const Gap(8),
            if (!customer.ativo) const SoBadge(label: 'Inativo'),
          ],
        ),
        const Gap(16),
        _Section(
          title: 'Dados',
          rows: [
            ('Razão social', customer.razaoSocial),
            (
              customer.tipoPessoa == 'F' ? 'CPF' : 'CNPJ',
              formatDocument(customer.documento),
            ),
            ('E-mail', customer.email),
            ('Telefone', formatPhone(customer.telefone)),
          ],
        ),
        const Gap(12),
        _Section(
          title: 'Endereço',
          rows: [
            ('Logradouro', endereco?.logradouro),
            ('Número', endereco?.numero),
            ('Complemento', endereco?.complemento),
            ('Bairro', endereco?.bairro),
            (
              'Cidade',
              endereco?.cidade == null
                  ? null
                  : endereco?.uf == null
                      ? endereco!.cidade
                      : '${endereco!.cidade}/${endereco.uf}',
            ),
            ('CEP', formatCep(endereco?.cep)),
          ],
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<(String, String?)> rows;

  const _Section({required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    final filled = rows.where((r) => (r.$2 ?? '').isNotEmpty).toList();
    const rotulo = TextStyle(
      fontFamily: soFontFamily,
      fontSize: 12,
      color: SoColor.muted,
    );

    return SoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SoSectionLabel(title),
          const Gap(12),
          if (filled.isEmpty)
            const Text('Sem informação', style: rotulo)
          else
            for (final row in filled) ...[
              if (row != filled.first) const Gap(10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 110,
                    child: Text(row.$1, style: rotulo),
                  ),
                  Expanded(
                    child: Text(
                      row.$2!,
                      style: const TextStyle(
                        fontFamily: soFontFamily,
                        fontSize: 14,
                        color: SoColor.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ],
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final String text;

  const _Message({required this.text});

  @override
  Widget build(BuildContext context) {
    // ListView e não Center: o RefreshIndicator precisa de algo rolável, e é
    // justamente na tela de erro que puxar para tentar de novo serve.
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.25),
        Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: soFontFamily,
              fontSize: 14,
              color: SoColor.muted,
            ),
          ),
        ),
      ],
    );
  }
}
