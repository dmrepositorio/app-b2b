// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:brasil_fields/brasil_fields.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/visit_registration/data/datasources/visit_registration_datasource.dart';
import 'package:app_jspecas/modules/visit_registration/presentation/pages/visit_registration_form_page.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

/// Os cadastros de visita que o vendedor logado já enviou, e o botão para
/// abrir uma ficha nova.
class VisitRegistrationsPage extends StatefulWidget {
  /// Quando nulo, vem do vendedor logado.
  final int? sellerCode;

  const VisitRegistrationsPage({super.key, this.sellerCode});

  @override
  State<VisitRegistrationsPage> createState() => _VisitRegistrationsPageState();
}

class _VisitRegistrationsPageState extends State<VisitRegistrationsPage> {
  late final VisitRegistrationDatasource _datasource;

  List<VisitRegistration> _registros = [];
  bool _isLoading = true;
  String? _message;

  int? get _sellerCode =>
      widget.sellerCode ?? getIt<MenuCubit>().user?.sellerId?.toInt();

  String get _sellerName {
    final user = getIt<MenuCubit>().user;
    return user?.fullName ?? user?.name ?? '';
  }

  @override
  void initState() {
    super.initState();
    _datasource =
        VisitRegistrationDatasource(restClient: getIt<RestClient>());
    _load();
  }

  Future<void> _load() async {
    final sellerCode = _sellerCode;

    if (sellerCode == null) {
      setState(() {
        _isLoading = false;
        _message = 'Faça login novamente para ver seus cadastros.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _message = null;
    });

    try {
      final registros = await _datasource.bySeller(sellerCode);
      if (!mounted) return;
      setState(() {
        _registros = registros;
        _message = registros.isEmpty ? 'Nenhum cadastro enviado.' : null;
      });
    } on ServerException catch (e) {
      if (!mounted) return;
      setState(() {
        _registros = [];
        _message = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _registros = [];
        _message = 'Não foi possível carregar os cadastros.';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openForm() async {
    final sellerCode = _sellerCode;
    if (sellerCode == null) return;

    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => VisitRegistrationFormPage(
          sellerCode: sellerCode,
          sellerName: _sellerName,
        ),
      ),
    );

    if (saved == true) await _load();
  }

  void _openDetails(VisitRegistration registro) {
    showSoDrawer<void>(
      context: context,
      title: formatarCnpj(registro.cnpj),
      subtitle: DateFormat('dd/MM/yyyy HH:mm').format(registro.createdAt),
      builder: (_) => _DetailsSheet(registro: registro),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(title: const Text('Cadastros de visita')),
      floatingActionButton: FloatingActionButton(
        onPressed: _openForm,
        tooltip: 'Novo cadastro',
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _message != null
              ? _EmptyState(message: _message!)
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                    itemCount: _registros.length,
                    separatorBuilder: (_, __) => const Gap(8),
                    itemBuilder: (context, index) => _RegistrationTile(
                      registro: _registros[index],
                      onTap: () => _openDetails(_registros[index]),
                    ),
                  ),
                ),
    );
  }
}

class _RegistrationTile extends StatelessWidget {
  final VisitRegistration registro;
  final VoidCallback onTap;

  const _RegistrationTile({required this.registro, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(SoRadius.md),
      child: SoCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DateBadge(date: registro.createdAt),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatarCnpj(registro.cnpj),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const Gap(2),
                  Text(
                    '${registro.tipoCadastro.label} · ${registro.cidade}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const Gap(2),
                  Text(
                    registro.regiao,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            if (registro.fotos.isNotEmpty) ...[
              const Gap(8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.photo_outlined,
                    size: 14,
                    color: colors.onSurfaceVariant,
                  ),
                  const Gap(2),
                  Text(
                    '${registro.fotos.length}',
                    style: textTheme.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Ficha inteira, só leitura. Não há edição: o formulário original também não
/// tinha, e o cadastro é o retrato do que o vendedor viu naquela visita.
class _DetailsSheet extends StatelessWidget {
  final VisitRegistration registro;

  const _DetailsSheet({required this.registro});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
          _Linha(label: 'Código do cliente', value: registro.codigoCliente),
          _Linha(label: 'Região destinada', value: registro.regiao),
          _Linha(label: 'Cidade', value: registro.cidade),
          _Linha(
            label: 'Telefone fixo',
            value: _telefone(registro.telefoneFixo),
          ),
          _Linha(label: 'Celular', value: _telefone(registro.celular)),
          _Linha(label: 'E-mail', value: registro.email),
          _Linha(
            label: 'Responsável financeiro',
            value: registro.responsavelFinanceiro,
          ),
          _Linha(label: 'Tipo de cadastro', value: registro.tipoCadastro.label),
          _Linha(
            label: 'Contrato Social / Req. Empresarial',
            value: registro.contratoSocial ? 'Sim' : 'Não',
          ),
          _Linha(label: 'Observações', value: registro.observacoes),
          _Linha(label: 'Vendedor', value: registro.sellerName),
          if (registro.fotos.isNotEmpty) ...[
            const Gap(12),
            Text(
              'Fotos',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const Gap(8),
            SizedBox(
              height: 120,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: registro.fotos.length,
                separatorBuilder: (_, __) => const Gap(8),
                itemBuilder: (context, index) => ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    registro.fotos[index].url,
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                    errorBuilder: (context, _, __) => Container(
                      width: 120,
                      height: 120,
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: const Icon(Icons.broken_image_outlined),
                    ),
                  ),
                ),
              ),
            ),
          ],
      ],
    );
  }

  String _telefone(String digitos) {
    if (digitos.isEmpty) return '';

    // O formatter do brasil_fields só cobre 10 e 11 dígitos; fora disso
    // devolve o que veio, que já é melhor do que estourar.
    if (digitos.length == 10 || digitos.length == 11) {
      return UtilBrasilFields.obterTelefone(digitos);
    }

    return digitos;
  }
}

/// CNPJ só com dígitos é ilegível na tela. Fora dos 14 dígitos mostra cru: é
/// dado antigo ou torto, e esconder isso atrapalharia mais do que ajudaria.
String formatarCnpj(String digitos) {
  if (digitos.length != 14) return digitos;
  return UtilBrasilFields.obterCnpj(digitos);
}

class _Linha extends StatelessWidget {
  final String label;
  final String value;

  const _Linha({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    if (value.isEmpty) return const SizedBox.shrink();

    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.labelSmall
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          const Gap(2),
          Text(value, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}

/// Lista fixa em vez de DateFormat com locale: o app nunca chama
/// initializeDateFormatting, então 'pt_BR' estoura em runtime.
const _meses = [
  'JAN',
  'FEV',
  'MAR',
  'ABR',
  'MAI',
  'JUN',
  'JUL',
  'AGO',
  'SET',
  'OUT',
  'NOV',
  'DEZ',
];

class _DateBadge extends StatelessWidget {
  final DateTime date;

  const _DateBadge({required this.date});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: 52,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            DateFormat('dd').format(date),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.onPrimaryContainer,
                ),
          ),
          Text(
            _meses[date.month - 1],
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.onPrimaryContainer,
                ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;

  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.assignment_outlined,
              size: 48,
              color: colors.onSurfaceVariant,
            ),
            const Gap(12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
