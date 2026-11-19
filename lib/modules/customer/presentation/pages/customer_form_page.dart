// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:gap/gap.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/modules/customer/data/datasources/customer_b2b_datasource.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

class CustomerFormPage extends StatefulWidget {
  /// Quando nulo, vem do vendedor logado.
  final int? sellerId;

  /// Preenchido = edição. Nulo = cadastro.
  final B2bCustomer? customer;

  /// Aproveitados no cadastro novo — é o prospect da agenda virando cliente.
  final String? initialName;
  final String? initialPhone;

  /// GPS do vendedor na frente do cliente. Vem do "Corrigir endereço" do
  /// check-in e é gravado no cadastro junto com o endereço.
  final ({double latitude, double longitude})? coordenadas;

  const CustomerFormPage({
    super.key,
    this.sellerId,
    this.customer,
    this.initialName,
    this.initialPhone,
    this.coordenadas,
  });

  @override
  State<CustomerFormPage> createState() => _CustomerFormPageState();
}

class _CustomerFormPageState extends State<CustomerFormPage> {
  late final CustomerB2bDatasource _datasource;
  final _formKey = GlobalKey<FormState>();

  final _document = TextEditingController();
  final _name = TextEditingController();
  final _corporateName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _cep = TextEditingController();
  final _number = TextEditingController();
  final _complement = TextEditingController();
  final _stateRegistration = TextEditingController();

  String _personType = 'J';

  /// O ERP grava a palavra ISENTO para quem não tem inscrição — em branco o
  /// Sankhya recusa o cadastro.
  bool _isTaxExempt = true;
  B2bAddress? _address;
  bool _isLookingUpCep = false;
  bool _isSaving = false;

  /// CEP que veio do ERP. Serve para saber se o usuário mexeu no endereço:
  /// sem mudança, o endereço nem entra no PUT.
  String _originalCep = '';

  bool get _isEdit => widget.customer != null;

  @override
  void initState() {
    super.initState();
    _datasource = CustomerB2bDatasource(restClient: getIt<RestClient>());

    final customer = widget.customer;
    if (customer == null) {
      _name.text = widget.initialName ?? '';
      _phone.text = (widget.initialPhone ?? '').replaceAll(RegExp(r'\D'), '');
      return;
    }

    _personType = customer.tipoPessoa ?? 'J';
    _document.text = customer.documento ?? '';
    _name.text = customer.nome;
    _corporateName.text = customer.razaoSocial ?? '';
    _email.text = customer.email ?? '';
    _phone.text = customer.telefone ?? '';
    _cep.text = customer.endereco?.cep ?? '';
    _originalCep = _cep.text.replaceAll(RegExp(r'\D'), '');
    _number.text = customer.endereco?.numero ?? '';
    _complement.text = customer.endereco?.complemento ?? '';
    _address = customer.endereco;

    final ie = (customer.inscricaoEstadual ?? '').trim();
    _isTaxExempt = ie.isEmpty || ie.toUpperCase() == 'ISENTO';
    _stateRegistration.text = _isTaxExempt ? '' : ie;
  }

  @override
  void dispose() {
    for (final c in [
      _document,
      _name,
      _corporateName,
      _email,
      _phone,
      _cep,
      _number,
      _complement,
      _stateRegistration,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  /// O endereço não é digitado: o ERP guarda logradouro/bairro/cidade por
  /// chave, então o CEP precisa resolver antes de salvar.
  Future<void> _lookupCep() async {
    final digits = _cep.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 8) return;

    setState(() {
      _isLookingUpCep = true;
      _address = null;
    });

    try {
      final address = await _datasource.lookupCep(digits);
      if (!mounted) return;
      setState(() => _address = address);
    } on ServerException catch (e) {
      if (!mounted) return;
      _toast(e.message);
    } catch (_) {
      if (!mounted) return;
      _toast('Não foi possível consultar o CEP.');
    } finally {
      if (mounted) setState(() => _isLookingUpCep = false);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final cepChanged =
        _cep.text.replaceAll(RegExp(r'\D'), '') != _originalCep;

    // No cadastro o endereço é obrigatório; na edição só se o CEP mudou.
    if (_address == null && (!_isEdit || cepChanged)) {
      _toast('Consulte o CEP antes de salvar.');
      return;
    }

    setState(() => _isSaving = true);

    try {
      final saved = _isEdit
          ? await _datasource.update(
              codparc: widget.customer!.codparc,
              name: _name.text.trim(),
              corporateName: _corporateName.text.trim(),
              // Vazio não vai: a API valida o formato e recusaria '' — o que
              // travava a edição de cliente sem e-mail no ERP.
              email: _email.text.trim().isEmpty ? null : _email.text.trim(),
              phone: _phone.text,
              postalCode: cepChanged ? _cep.text : null,
              addressNumber: _number.text.trim(),
              complement: _complement.text.trim(),
              latitude: widget.coordenadas?.latitude,
              longitude: widget.coordenadas?.longitude,
            )
          : await _datasource.create(
              name: _name.text.trim(),
              corporateName: _corporateName.text.trim(),
              document: _document.text,
              personType: _personType,
              email: _email.text.trim(),
              phone: _phone.text,
              postalCode: _cep.text,
              addressNumber: _number.text.trim(),
              complement: _complement.text.trim(),
              stateRegistration:
                  _isTaxExempt ? 'ISENTO' : _stateRegistration.text.trim(),
              sellerId:
                  widget.sellerId ?? getIt<MenuCubit>().user?.sellerId?.toInt(),
            );

      if (!mounted) return;
      _toast(_isEdit
          ? 'Cliente ${saved.codparc} atualizado.'
          : 'Cliente ${saved.codparc} cadastrado com sucesso.');
      // Devolve o cliente, não um bool: quem abriu daqui da agenda precisa do
      // CODPARC para ligar a visita.
      //
      // Navigator, não context.pop do go_router: esta tela é aberta pelos
      // dois caminhos (rota nomeada no +, push direto na edição).
      Navigator.of(context).pop(saved);
    } on ServerException catch (e) {
      if (!mounted) return;
      _toast(e.message);
    } catch (_) {
      if (!mounted) return;
      _toast(_isEdit
          ? 'Não foi possível salvar as alterações.'
          : 'Não foi possível cadastrar o cliente.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isCompany = _personType == 'J';

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Editar cliente' : 'Novo cliente'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            if (widget.coordenadas != null) ...[
              Text(
                'Corrija o endereço e salve. A localização do seu GPS também '
                'será gravada no cadastro do cliente.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const Gap(16),
            ],
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'J', label: Text('Jurídica')),
                ButtonSegment(value: 'F', label: Text('Física')),
              ],
              selected: {_personType},
              // Identidade fiscal não muda pelo app: a API recusa.
              onSelectionChanged: _isEdit
                  ? null
                  : (s) => setState(() => _personType = s.first),
            ),
            const Gap(16),
            TextFormField(
              controller: _document,
              readOnly: _isEdit,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(isCompany ? 14 : 11),
              ],
              decoration: soInputDecoration(
                label: isCompany ? 'CNPJ' : 'CPF',
              ).copyWith(helperText: _isEdit ? 'Não pode ser alterado' : null),
              validator: (v) {
                final d = (v ?? '').replaceAll(RegExp(r'\D'), '');
                if (d.isEmpty) return 'Informe o ${isCompany ? 'CNPJ' : 'CPF'}';
                if (d.length != (isCompany ? 14 : 11)) {
                  return '${isCompany ? 'CNPJ' : 'CPF'} incompleto';
                }
                return null;
              },
            ),
            const Gap(12),
            // O Sankhya recusa o cadastro sem inscrição estadual; quem não tem
            // entra como ISENTO, que e' o que o ERP guarda nesses casos.
            CheckboxListTile(
              value: _isTaxExempt,
              onChanged: _isEdit
                  ? null
                  : (v) => setState(() {
                        _isTaxExempt = v ?? false;
                        if (_isTaxExempt) _stateRegistration.clear();
                      }),
              title: const Text('Isento de inscrição estadual'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
            ),
            if (!_isTaxExempt) ...[
              const Gap(4),
              TextFormField(
                controller: _stateRegistration,
                readOnly: _isEdit,
                textCapitalization: TextCapitalization.characters,
                maxLength: 16,
                decoration: soInputDecoration(label: 'Inscrição estadual')
                    .copyWith(
                  helperText: _isEdit ? 'Não pode ser alterada' : null,
                  counterText: '',
                ),
                validator: (v) => (v ?? '').trim().isEmpty
                    ? 'Informe a inscrição ou marque isento'
                    : null,
              ),
            ],
            const Gap(12),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              maxLength: 100,
              decoration: soInputDecoration(label: 'Nome fantasia')
                  .copyWith(counterText: ''),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Informe o nome' : null,
            ),
            const Gap(12),
            TextFormField(
              controller: _corporateName,
              textCapitalization: TextCapitalization.words,
              maxLength: 100,
              decoration: soInputDecoration(label: 'Razão social').copyWith(
                helperText: 'Se vazio, usa o nome fantasia',
                counterText: '',
              ),
            ),
            const Gap(12),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              maxLength: 80,
              decoration:
                  soInputDecoration(label: 'E-mail').copyWith(counterText: ''),
              validator: (v) {
                final t = (v ?? '').trim();
                if (t.isEmpty) return null;
                return t.contains('@') && t.contains('.')
                    ? null
                    : 'E-mail inválido';
              },
            ),
            const Gap(12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(13),
              ],
              decoration: soInputDecoration(
                label: 'Telefone',
                hint: 'DDD + número',
              ),
            ),
            const Gap(24),
            Text(
              'Endereço',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const Gap(12),
            TextFormField(
              controller: _cep,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(8),
              ],
              onChanged: (v) {
                if (v.replaceAll(RegExp(r'\D'), '').length == 8) _lookupCep();
              },
              decoration: soInputDecoration(label: 'CEP').copyWith(
                suffixIcon: _isLookingUpCep
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : IconButton(
                        icon: const Icon(Icons.search),
                        onPressed: _lookupCep,
                      ),
              ),
              validator: (v) {
                final d = (v ?? '').replaceAll(RegExp(r'\D'), '');
                if (d.length != 8) return 'CEP deve ter 8 dígitos';
                return null;
              },
            ),
            if (_address != null) ...[
              const Gap(8),
              _AddressPreview(address: _address!),
            ],
            const Gap(12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 110,
                  child: TextFormField(
                    controller: _number,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: soInputDecoration(label: 'Número'),
                  ),
                ),
                const Gap(12),
                Expanded(
                  child: TextFormField(
                    controller: _complement,
                    maxLength: 70,
                    decoration: soInputDecoration(label: 'Complemento')
                        .copyWith(counterText: ''),
                  ),
                ),
              ],
            ),
            const Gap(24),
            SoButton(
              label: _isEdit ? 'Salvar alterações' : 'Cadastrar cliente',
              loading: _isSaving,
              onPressed: _isSaving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressPreview extends StatelessWidget {
  final B2bAddress address;

  const _AddressPreview({required this.address});

  @override
  Widget build(BuildContext context) {
    return SoCard(
      child: Row(
        children: [
          const Icon(Icons.place_outlined, size: 18, color: SoColor.muted),
          const Gap(8),
          Expanded(
            child: Text(
              address.resumo,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: SoColor.muted,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
