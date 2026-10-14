// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:gap/gap.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/modules/company/data/datasources/company_datasource.dart';
import 'package:app_jspecas/modules/customer/data/datasources/customer_b2b_datasource.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

/// Autocadastro da empresa.
///
/// Dois caminhos no mesmo formulário: quem já é cliente informa só CNPJ e
/// senha; quem ainda não é preenche os dados e a API cria o parceiro no ERP
/// antes da conta.
class CompanyRegisterPage extends StatefulWidget {
  final CompanyDatasource? datasource;
  final CustomerB2bDatasource? customers;

  const CompanyRegisterPage({super.key, this.datasource, this.customers});

  @override
  State<CompanyRegisterPage> createState() => _CompanyRegisterPageState();
}

class _CompanyRegisterPageState extends State<CompanyRegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _cnpj = TextEditingController();
  final _senha = TextEditingController();
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _telefone = TextEditingController();
  final _cep = TextEditingController();
  final _numero = TextEditingController();
  final _ie = TextEditingController();

  bool _isento = false;
  bool _salvando = false;
  String? _erro;
  String? _sucesso;

  /// Nulo = ainda não conferimos. Decide se o formulário mostra os campos
  /// cadastrais ou só CNPJ e senha.
  bool? _jaECliente;
  bool _conferindo = false;

  CompanyDatasource get _api =>
      widget.datasource ?? CompanyDatasource(restClient: getIt<RestClient>());

  CustomerB2bDatasource get _clientes =>
      widget.customers ?? CustomerB2bDatasource(restClient: getIt<RestClient>());

  @override
  void dispose() {
    for (final c in [
      _cnpj,
      _senha,
      _nome,
      _email,
      _telefone,
      _cep,
      _numero,
      _ie,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String get _documento => _cnpj.text.replaceAll(RegExp(r'\D'), '');

  Future<void> _conferirCnpj() async {
    if (_documento.length != 14) {
      setState(() => _erro = 'O CNPJ precisa ter 14 dígitos.');
      return;
    }

    setState(() {
      _conferindo = true;
      _erro = null;
    });

    try {
      final encontrados = await _clientes.search(_documento);
      if (!mounted) return;
      setState(() {
        _conferindo = false;
        _jaECliente = encontrados.isNotEmpty;
        if (encontrados.isNotEmpty) _nome.text = encontrados.first.nome;
      });
    } catch (e) {
      if (!mounted) return;
      // Não achar não é erro: significa que é cadastro novo.
      setState(() {
        _conferindo = false;
        _jaECliente = false;
      });
    }
  }

  Future<void> _cadastrar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _salvando = true;
      _erro = null;
    });

    try {
      final detalhes = await _api.register(
        cnpj: _documento,
        password: _senha.text,
        cadastro: _jaECliente == true
            ? null
            : {
                'name': _nome.text.trim(),
                'document': _documento,
                'person_type': 'J',
                'email': _email.text.trim(),
                'phone': _telefone.text.replaceAll(RegExp(r'\D'), ''),
                'postal_code': _cep.text.replaceAll(RegExp(r'\D'), ''),
                'address_number': _numero.text.trim(),
                'state_registration': _isento ? 'ISENTO' : _ie.text.trim(),
              },
      );

      if (!mounted) return;
      setState(() {
        _salvando = false;
        _sucesso = detalhes;
      });
    } on ServerException catch (e) {
      if (!mounted) return;
      // A recusa costuma vir do ERP e ser acionável ("informe a Insc.
      // Estadual"). Genérico aqui deixaria o usuário sem saída.
      setState(() {
        _salvando = false;
        _erro = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _salvando = false;
        _erro = 'Não foi possível concluir o cadastro.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_sucesso != null) return _telaSucesso();

    final novo = _jaECliente == false;

    return Scaffold(
      appBar: AppBar(title: const Text('Criar conta')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
              controller: _cnpj,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              enabled: _jaECliente == null,
              decoration: soInputDecoration(label: 'CNPJ'),
              validator: (v) => (v ?? '').replaceAll(RegExp(r'\D'), '').length ==
                      14
                  ? null
                  : 'Informe os 14 dígitos',
            ),
            const Gap(16),
            if (_jaECliente == null)
              SoButton(
                label: _conferindo ? 'Conferindo...' : 'Continuar',
                loading: _conferindo,
                onPressed: _conferindo ? null : _conferirCnpj,
              ),
            if (_jaECliente == true) ...[
              Text(
                'Empresa já cadastrada como cliente. Defina uma senha para acessar.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const Gap(16),
            ],
            if (novo) ...[
              Text(
                'Empresa ainda não cadastrada. Preencha os dados abaixo.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const Gap(16),
              _campo(_nome, 'Razão social', obrigatorio: true),
              _campo(_email, 'E-mail',
                  obrigatorio: true, tipo: TextInputType.emailAddress),
              _campo(_telefone, 'Telefone', tipo: TextInputType.phone),
              _campo(_cep, 'CEP', obrigatorio: true, tipo: TextInputType.number),
              _campo(_numero, 'Número', tipo: TextInputType.number),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _isento,
                onChanged: (v) => setState(() => _isento = v ?? false),
                title: const Text('Isento de Inscrição Estadual'),
              ),
              if (!_isento)
                _campo(_ie, 'Inscrição Estadual', obrigatorio: true),
            ],
            if (_jaECliente != null) ...[
              _campo(_senha, 'Senha (mínimo 8 caracteres)',
                  obrigatorio: true, senha: true),
              const Gap(8),
              if (_erro != null) ...[
                Text(
                  _erro!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                const Gap(16),
              ],
              SoButton(
                label: _salvando ? 'Enviando...' : 'Criar conta',
                loading: _salvando,
                onPressed: _salvando ? null : _cadastrar,
              ),
            ] else if (_erro != null) ...[
              const Gap(16),
              Text(
                _erro!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _campo(
    TextEditingController controller,
    String label, {
    bool obrigatorio = false,
    bool senha = false,
    TextInputType? tipo,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        obscureText: senha,
        keyboardType: tipo,
        decoration: soInputDecoration(label: label),
        validator: (v) {
          final texto = (v ?? '').trim();
          if (obrigatorio && texto.isEmpty) return 'Campo obrigatório';
          if (senha && texto.length < 8) return 'Mínimo de 8 caracteres';
          return null;
        },
      ),
    );
  }

  Widget _telaSucesso() {
    return Scaffold(
      appBar: AppBar(title: const Text('Criar conta')),
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.mark_email_read_outlined, size: 56),
            const Gap(16),
            Text(_sucesso!, textAlign: TextAlign.center),
            const Gap(24),
            SoButton(
              label: 'Voltar para o login',
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
  }
}
