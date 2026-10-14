// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:brasil_fields/brasil_fields.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/utils/validators.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_picker.dart';
import 'package:app_jspecas/modules/visit_registration/data/datasources/visit_registration_datasource.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

/// Formulário de cadastro de cliente em visita — o que era o Google Forms
/// "VISITAS CLIENTES SOCIAL DISTRIBUIDORA".
///
/// O original perguntava "Promotor" e "Consultor direcionado" porque uma
/// pessoa preenchia e direcionava para outra. Aqui os dois são o vendedor
/// logado, então saem da sessão em vez de virarem campo na tela.
class VisitRegistrationFormPage extends StatefulWidget {
  final int sellerCode;
  final String sellerName;

  const VisitRegistrationFormPage({
    super.key,
    required this.sellerCode,
    required this.sellerName,
  });

  @override
  State<VisitRegistrationFormPage> createState() =>
      _VisitRegistrationFormPageState();
}

class _VisitRegistrationFormPageState extends State<VisitRegistrationFormPage> {
  late final VisitRegistrationDatasource _datasource;
  final _formKey = GlobalKey<FormState>();

  final _cidade = TextEditingController();
  final _cnpj = TextEditingController();
  final _telefoneFixo = TextEditingController();
  final _celular = TextEditingController();
  final _email = TextEditingController();
  final _responsavelFinanceiro = TextEditingController();
  final _observacoes = TextEditingController();

  /// Cliente escolhido na carteira. O CODPARC é o que vai gravado; o nome fica
  /// só na tela, para o vendedor conferir o que selecionou.
  int? _codparc;
  String _clienteNome = '';

  String? _regiao;
  TipoCadastro? _tipoCadastro;
  bool? _contratoSocial;
  final List<XFile> _fotos = [];

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _datasource = VisitRegistrationDatasource(restClient: getIt<RestClient>());
  }

  @override
  void dispose() {
    for (final c in [
      _cidade,
      _cnpj,
      _telefoneFixo,
      _celular,
      _email,
      _responsavelFinanceiro,
      _observacoes,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  /// O código do cliente sai da carteira do vendedor, não da digitação: é um
  /// CODPARC, e digitado à mão vira número errado.
  Future<void> _escolherCliente() async {
    final cliente = await CustomerPicker.show(
      context,
      sellerId: widget.sellerCode,
    );

    if (cliente == null) return;

    setState(() {
      _codparc = cliente.codparc;
      _clienteNome = cliente.nome;
    });
  }

  Future<void> _adicionarFotos(ImageSource source) async {
    final restantes = kMaxFotos - _fotos.length;

    if (restantes <= 0) {
      _toast('Limite de $kMaxFotos fotos atingido.');
      return;
    }

    final picker = ImagePicker();
    final List<XFile> escolhidas;

    if (source == ImageSource.camera) {
      final foto = await picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
      );
      escolhidas = foto == null ? const [] : [foto];
    } else {
      escolhidas = await picker.pickMultiImage();
    }

    if (escolhidas.isEmpty || !mounted) return;

    if (escolhidas.length > restantes) {
      _toast('Só cabem mais $restantes foto(s). As demais foram ignoradas.');
    }

    setState(() => _fotos.addAll(escolhidas.take(restantes)));
  }

  void _escolherOrigemDaFoto() {
    showSoDrawer<void>(
      context: context,
      title: 'Adicionar foto',
      builder: (sheetContext) => Column(
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Tirar foto'),
            onTap: () {
              Navigator.of(sheetContext).pop();
              _adicionarFotos(ImageSource.camera);
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Escolher da galeria'),
            onTap: () {
              Navigator.of(sheetContext).pop();
              _adicionarFotos(ImageSource.gallery);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    // Os campos que não são TextFormField ficam de fora do Form, então a
    // conferência deles é aqui. Antes do validate() de propósito: rolar a tela
    // até um erro lá embaixo é pior do que a mensagem direta.
    if (_codparc == null) {
      return _toast('Selecione o cliente na sua carteira.');
    }
    if (_regiao == null) return _toast('Selecione a região destinada.');
    if (_tipoCadastro == null) return _toast('Selecione o tipo de cadastro.');
    if (_contratoSocial == null) {
      return _toast('Informe se tem Contrato Social / Req. Empresarial.');
    }
    if (_fotos.isEmpty) {
      return _toast('Adicione ao menos uma foto da fachada ou do interior.');
    }

    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);

    try {
      await _datasource.create(
        sellerCode: widget.sellerCode,
        sellerName: widget.sellerName,
        codigoCliente: _codparc!.toString(),
        regiao: _regiao!,
        cidade: _cidade.text.trim(),
        cnpj: _somenteDigitos(_cnpj.text),
        telefoneFixo: _somenteDigitos(_telefoneFixo.text),
        celular: _somenteDigitos(_celular.text),
        email: _email.text.trim(),
        responsavelFinanceiro: _responsavelFinanceiro.text.trim(),
        tipoCadastro: _tipoCadastro!,
        contratoSocial: _contratoSocial!,
        observacoes: _observacoes.text.trim(),
        fotos: _fotos,
      );

      if (!mounted) return;
      _toast('Cadastro enviado.');
      Navigator.of(context).pop(true);
    } on ServerException catch (e) {
      if (!mounted) return;
      _toast(e.message);
    } catch (_) {
      if (!mounted) return;
      _toast('Não foi possível enviar o cadastro.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String _somenteDigitos(String value) => value.replaceAll(RegExp(r'\D'), '');

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cadastro de visita')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            _ClienteField(
              codparc: _codparc,
              nome: _clienteNome,
              onTap: _escolherCliente,
            ),
            const Gap(12),
            DropdownButtonFormField<String>(
              value: _regiao,
              isExpanded: true,
              decoration: soInputDecoration(label: 'Região destinada'),
              items: [
                for (final regiao in kRegioes)
                  DropdownMenuItem(value: regiao, child: Text(regiao)),
              ],
              onChanged: (v) => setState(() => _regiao = v),
              validator: (v) => v == null ? 'Selecione a região' : null,
            ),
            const Gap(12),
            _Campo(
              controller: _cidade,
              label: 'Cidade',
              maxLength: 80,
              textCapitalization: TextCapitalization.words,
            ),
            const Gap(12),
            _Campo(
              controller: _cnpj,
              label: 'CNPJ',
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                CnpjInputFormatter(),
              ],
              validator: Validators.cnpj,
            ),
            const Gap(12),
            _Campo(
              controller: _telefoneFixo,
              label: 'Telefone Fixo',
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                TelefoneInputFormatter(),
              ],
            ),
            const Gap(12),
            _Campo(
              controller: _celular,
              label: 'Celular',
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                TelefoneInputFormatter(),
              ],
            ),
            const Gap(12),
            _Campo(
              controller: _email,
              label: 'e-mail',
              keyboardType: TextInputType.emailAddress,
              maxLength: 120,
              validator: (v) {
                final texto = (v ?? '').trim();
                if (texto.isEmpty) return 'Campo obrigatório';
                // Casa com o @IsEmail da API: sem isso o erro só aparece
                // depois de subir as fotos.
                final valido = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                return valido.hasMatch(texto) ? null : 'E-mail inválido';
              },
            ),
            const Gap(12),
            _Campo(
              controller: _responsavelFinanceiro,
              label: 'Responsável Financeiro',
              maxLength: 120,
              textCapitalization: TextCapitalization.words,
            ),
            const Gap(20),
            _Opcoes<TipoCadastro>(
              label: 'Tipo de cadastro',
              value: _tipoCadastro,
              opcoes: {
                for (final t in TipoCadastro.values) t: t.label,
              },
              onChanged: (v) => setState(() => _tipoCadastro = v),
            ),
            const Gap(20),
            _Opcoes<bool>(
              label: 'Contrato Social / Req. Empresarial',
              value: _contratoSocial,
              opcoes: const {true: 'Sim', false: 'Não'},
              onChanged: (v) => setState(() => _contratoSocial = v),
            ),
            const Gap(20),
            _Fotos(
              fotos: _fotos,
              onAdicionar: _escolherOrigemDaFoto,
              onRemover: (i) => setState(() => _fotos.removeAt(i)),
            ),
            const Gap(20),
            _Campo(
              controller: _observacoes,
              label: 'Observações',
              maxLength: 1000,
              maxLines: 3,
            ),
            const Gap(24),
            SoButton(
              label: 'Enviar cadastro',
              loading: _isSaving,
              onPressed: _isSaving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}

/// Campo do cliente. Não é TextField: o valor não se digita, se escolhe na
/// carteira — tocar abre a busca.
class _ClienteField extends StatelessWidget {
  final int? codparc;
  final String nome;
  final VoidCallback onTap;

  const _ClienteField({
    required this.codparc,
    required this.nome,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final vazio = codparc == null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: InputDecorator(
        decoration: soInputDecoration(label: 'Código do cliente'),
        child: Row(
          children: [
            Icon(
              vazio ? Icons.person_search_outlined : Icons.person_outline,
              size: 18,
              color: colors.onSurfaceVariant,
            ),
            const Gap(8),
            Expanded(
              child: Text(
                vazio ? 'Buscar na carteira' : '#$codparc · $nome',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: vazio ? colors.onSurfaceVariant : null),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Todo campo de texto da ficha é obrigatório, então o validator padrão é
/// "não pode ficar vazio". CNPJ e e-mail passam o seu próprio.
class _Campo extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final int? maxLength;
  final int maxLines;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;

  const _Campo({
    required this.controller,
    required this.label,
    this.maxLength,
    this.maxLines = 1,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      inputFormatters: inputFormatters,
      maxLength: maxLength,
      maxLines: maxLines,
      decoration: soInputDecoration(label: label).copyWith(
        alignLabelWithHint: maxLines > 1,
        counterText: '',
      ),
      validator: validator ?? _obrigatorio,
    );
  }

  /// `Validators.empty` não apara espaços, e a API apara antes de conferir —
  /// um campo só com espaços passaria aqui e seria recusado lá, depois de as
  /// fotos já terem subido.
  static String? _obrigatorio(String? value) =>
      (value ?? '').trim().isEmpty ? 'Campo obrigatório' : null;
}

/// Escolha única, como os botões de rádio do formulário original. Começa sem
/// nada marcado: o campo é obrigatório, e um padrão marcado passaria por
/// resposta sem o vendedor ter olhado.
class _Opcoes<T> extends StatelessWidget {
  final String label;
  final T? value;
  final Map<T, String> opcoes;
  final ValueChanged<T> onChanged;

  const _Opcoes({
    required this.label,
    required this.value,
    required this.opcoes,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.labelLarge?.copyWith(color: colors.onSurfaceVariant),
        ),
        const Gap(8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final opcao in opcoes.entries)
              ChoiceChip(
                label: Text(opcao.value),
                selected: value == opcao.key,
                // Sem onSelected quando já está marcado o chip não desmarca:
                // desmarcar deixaria o campo obrigatório vazio de novo.
                onSelected: (_) => onChanged(opcao.key),
              ),
          ],
        ),
      ],
    );
  }
}

class _Fotos extends StatelessWidget {
  final List<XFile> fotos;
  final VoidCallback onAdicionar;
  final ValueChanged<int> onRemover;

  const _Fotos({
    required this.fotos,
    required this.onAdicionar,
    required this.onRemover,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Fotos (fachada / interior)',
          style: textTheme.labelLarge?.copyWith(color: colors.onSurfaceVariant),
        ),
        const Gap(4),
        Text(
          '${fotos.length} de $kMaxFotos',
          style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
        const Gap(8),
        if (fotos.isNotEmpty)
          SizedBox(
            height: 96,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: fotos.length,
              separatorBuilder: (_, __) => const Gap(8),
              itemBuilder: (context, index) => _Miniatura(
                foto: fotos[index],
                onRemover: () => onRemover(index),
              ),
            ),
          ),
        if (fotos.isNotEmpty) const Gap(8),
        SoButton(
          label: 'Adicionar foto',
          variant: SoButtonVariant.outline,
          onPressed: onAdicionar,
        ),
      ],
    );
  }
}

class _Miniatura extends StatelessWidget {
  final XFile foto;
  final VoidCallback onRemover;

  const _Miniatura({required this.foto, required this.onRemover});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            File(foto.path),
            width: 96,
            height: 96,
            fit: BoxFit.cover,
            errorBuilder: (context, _, __) => Container(
              width: 96,
              height: 96,
              color: colors.surfaceContainerHighest,
              child: Icon(Icons.image_outlined, color: colors.onSurfaceVariant),
            ),
          ),
        ),
        Positioned(
          top: 2,
          right: 2,
          child: InkWell(
            onTap: onRemover,
            child: Container(
              decoration: BoxDecoration(
                color: SoColor.scrim,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(2),
              child: const Icon(Icons.close, size: 16, color: SoColor.onPrimary),
            ),
          ),
        ),
      ],
    );
  }
}
