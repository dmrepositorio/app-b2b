// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_picker.dart';
import 'package:app_jspecas/modules/visit/data/datasources/visit_datasource.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

class VisitFormPage extends StatefulWidget {
  final int sellerId;

  /// Preenchida = edição. Nula = nova visita.
  final Visit? visit;

  const VisitFormPage({super.key, required this.sellerId, this.visit});

  @override
  State<VisitFormPage> createState() => _VisitFormPageState();
}

class _VisitFormPageState extends State<VisitFormPage> {
  late final VisitDatasource _datasource;
  final _formKey = GlobalKey<FormState>();

  final _customerName = TextEditingController();
  final _phone = TextEditingController();
  final _notes = TextEditingController();

  DateTime? _date;
  TimeOfDay? _time;
  bool _isSaving = false;

  /// Preenchido quando a visita é de um cliente cadastrado.
  int? _codparc;

  /// Prospect digitado à mão (sem codparc). Cadastrado usa o drawer.
  bool _manualCustomerEntry = false;

  bool get _isEdit => widget.visit != null;

  @override
  void initState() {
    super.initState();
    _datasource = VisitDatasource(restClient: getIt<RestClient>());

    final visit = widget.visit;
    if (visit == null) return;

    _codparc = visit.codparc;
    _customerName.text = visit.customerName;
    _phone.text = visit.phone ?? '';
    _notes.text = visit.notes ?? '';
    _date = DateTime(
      visit.scheduledAt.year,
      visit.scheduledAt.month,
      visit.scheduledAt.day,
    );
    _time = TimeOfDay.fromDateTime(visit.scheduledAt);
    _manualCustomerEntry = visit.codparc == null;
  }

  @override
  void dispose() {
    for (final c in [_customerName, _phone, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Atalho: puxa nome e telefone de quem já é cliente, em vez de redigitar.
  Future<void> _pickCustomer() async {
    final customer = await CustomerPicker.show(
      context,
      sellerId: widget.sellerId,
    );

    if (customer == null) return;

    setState(() {
      _manualCustomerEntry = false;
      _codparc = customer.codparc;
      _customerName.text = customer.nome;
      if ((customer.telefone ?? '').isNotEmpty) {
        _phone.text = customer.telefone!;
      }
    });
  }

  Widget _buildCustomerField() {
    if (_manualCustomerEntry) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Campo(
            rotulo: 'Nome do prospect',
            child: TextFormField(
              controller: _customerName,
              textCapitalization: TextCapitalization.words,
              maxLength: 100,
              style: _estilo(14),
              decoration: _decoracao(hint: 'Como o cliente se apresenta')
                  .copyWith(counterText: ''),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Informe o cliente' : null,
            ),
          ),
          const Gap(12),
          _Link(
            icon: Icons.person_search_outlined,
            texto: 'Selecionar da carteira',
            onTap: () => setState(() => _manualCustomerEntry = false),
          ),
        ],
      );
    }

    final nome = _customerName.text.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormField<String>(
          initialValue: _customerName.text,
          validator: (v) =>
              (v ?? '').trim().isEmpty ? 'Informe o cliente' : null,
          builder: (state) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _LinhaEscolha(
                icon: Icons.person_search_outlined,
                titulo: nome.isEmpty ? 'Selecionar da carteira' : nome,
                subtitulo: nome.isEmpty ? null : 'Toque para trocar',
                tracejada: nome.isEmpty,
                erro: state.hasError,
                onTap: () async {
                  await _pickCustomer();
                  state.didChange(_customerName.text);
                },
              ),
              if (state.errorText != null) ...[
                const Gap(6),
                Text(state.errorText!,
                    style: _estilo(12, cor: SoColor.danger)),
              ],
            ],
          ),
        ),
        if (_codparc != null) ...[
          const Gap(10),
          Align(
            alignment: Alignment.centerLeft,
            child: InputChip(
              avatar: const Icon(Icons.link, size: 16, color: SoColor.primary),
              label: Text('Cliente #$_codparc'),
              labelStyle: _estilo(12, peso: FontWeight.w600),
              backgroundColor: SoColor.primaryTint,
              side: BorderSide.none,
              shape: const StadiumBorder(),
              // Ícone explícito: o padrão do chip muda entre versões.
              deleteIcon: const Icon(Icons.close, size: 16),
              onDeleted: () => setState(() => _codparc = null),
              deleteIconColor: SoColor.muted,
            ),
          ),
        ],
        const Gap(12),
        _Link(
          icon: Icons.edit_outlined,
          texto: 'Prospect sem cadastro — digitar nome',
          onTap: () => setState(() {
            _manualCustomerEntry = true;
            _codparc = null;
          }),
        ),
      ],
    );
  }

  /// Atalho de data: hoje, amanhã ou daqui a uma semana.
  void _dataDaqui(int dias) {
    final hoje = DateUtils.dateOnly(DateTime.now());
    setState(() => _date = hoje.add(Duration(days: dias)));
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );

    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 9, minute: 0),
    );

    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_date == null || _time == null) {
      _toast('Informe a data e a hora da visita.');
      return;
    }

    final scheduledAt = DateTime(
      _date!.year,
      _date!.month,
      _date!.day,
      _time!.hour,
      _time!.minute,
    );

    setState(() => _isSaving = true);

    try {
      if (_isEdit) {
        await _datasource.update(
          id: widget.visit!.id,
          codparc: _codparc,
          customerName: _customerName.text.trim(),
          phone: _phone.text.trim(),
          scheduledAt: scheduledAt,
          notes: _notes.text.trim(),
        );
      } else {
        await _datasource.create(
          sellerId: widget.sellerId,
          codparc: _codparc,
          customerName: _customerName.text.trim(),
          phone: _phone.text.trim(),
          scheduledAt: scheduledAt,
          notes: _notes.text.trim(),
        );
      }

      if (!mounted) return;
      _toast(_isEdit ? 'Visita atualizada.' : 'Visita agendada.');
      Navigator.of(context).pop(true);
    } on ServerException catch (e) {
      if (!mounted) return;
      _toast(e.message);
    } catch (_) {
      if (!mounted) return;
      _toast('Não foi possível salvar a visita.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  void _showFaq() {
    showSoDrawer<void>(
      context: context,
      title: 'Como agendar uma visita',
      builder: (_) => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FaqItem(
            icon: Icons.person_search_outlined,
            text:
                'Toque em “Selecionar da carteira” para escolher alguém já cadastrado no ERP.',
          ),
          Gap(12),
          _FaqItem(
            icon: Icons.edit_outlined,
            text:
                'Prospect sem cadastro? Use “digitar nome” e informe o nome manualmente.',
          ),
          Gap(12),
          _FaqItem(
            icon: Icons.calendar_today_outlined,
            text: 'Data e hora são obrigatórias para salvar o agendamento.',
          ),
          Gap(12),
          _FaqItem(
            icon: Icons.notes_outlined,
            text:
                'Observação é opcional — use para lembrete do que levar ou tratar na visita.',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hoje = DateUtils.dateOnly(DateTime.now());

    return Scaffold(
      backgroundColor: SoColor.background,
      appBar: SoHeader(
        title: _isEdit ? 'Editar visita' : 'Agendar visita',
        showBack: true,
        // O padrão (60) não cabe o botão voltar de 48 + respiros: estoura.
        height: 71,
        mark: _IconeTopo(
          icon: Icons.help_outline_rounded,
          tooltip: 'Ajuda',
          onPressed: _showFaq,
        ),
      ),
      bottomNavigationBar: _Rodape(
        child: SoButton(
          label: _isEdit ? 'Salvar alterações' : 'Agendar visita',
          loading: _isSaving,
          onPressed: _isSaving ? null : _save,
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            _Secao(
              rotulo: 'Cliente',
              children: [_buildCustomerField()],
            ),
            const Gap(16),
            _Secao(
              rotulo: 'Quando',
              espaco: 14,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _Campo(
                        rotulo: 'Data',
                        child: _PickerField(
                          icon: Icons.calendar_today_outlined,
                          value: _date == null
                              ? null
                              : DateFormat('dd/MM/yyyy').format(_date!),
                          onTap: _pickDate,
                        ),
                      ),
                    ),
                    const Gap(10),
                    Expanded(
                      child: _Campo(
                        rotulo: 'Hora',
                        child: _PickerField(
                          icon: Icons.schedule_outlined,
                          value: _time?.format(context),
                          onTap: _pickTime,
                        ),
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (rotulo, dias) in const [
                      ('Hoje', 0),
                      ('Amanhã', 1),
                      ('Próx. semana', 7),
                    ])
                      _Atalho(
                        rotulo: rotulo,
                        ativo: _date == hoje.add(Duration(days: dias)),
                        onTap: () => _dataDaqui(dias),
                      ),
                  ],
                ),
              ],
            ),
            const Gap(16),
            _Secao(
              rotulo: 'Detalhes',
              espaco: 14,
              children: [
                _Campo(
                  rotulo: 'Telefone',
                  child: TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(13),
                    ],
                    style: _estilo(14),
                    decoration: _decoracao(hint: 'DDD + número'),
                  ),
                ),
                _Campo(
                  rotulo: 'Observação',
                  child: TextFormField(
                    controller: _notes,
                    maxLength: 255,
                    minLines: 3,
                    maxLines: 3,
                    style: _estilo(14),
                    decoration: _decoracao(
                      hint: 'Objetivo da visita, produtos a apresentar…',
                    ).copyWith(counterText: ''),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FaqItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FaqItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: SoColor.primary),
        const Gap(12),
        Expanded(child: Text(text)),
      ],
    );
  }
}

// ------------------------------------------------- peças visuais da tela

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
    errorBorder: borda(SoColor.danger),
    focusedErrorBorder: borda(SoColor.danger, 1.5),
    errorStyle: _estilo(12, cor: SoColor.danger),
  );
}

/// Card de seção: rótulo em caixa alta e o conteúdo com espaço fixo.
class _Secao extends StatelessWidget {
  final String rotulo;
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
          SoSectionLabel(rotulo),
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

/// Campo que abre um seletor. Não é TextField: o valor não se digita.
class _PickerField extends StatelessWidget {
  final IconData icon;
  final String? value;
  final VoidCallback onTap;

  const _PickerField({
    required this.icon,
    required this.value,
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
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Icon(icon, size: 20, color: SoColor.muted),
              const Gap(8),
              Expanded(
                child: Text(
                  value ?? 'Selecionar',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _estilo(
                    14,
                    cor: value == null ? SoColor.neutral400 : SoColor.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pílula de atalho de data: a escolhida fica laranja-clara.
class _Atalho extends StatelessWidget {
  final String rotulo;
  final bool ativo;
  final VoidCallback onTap;

  const _Atalho({
    required this.rotulo,
    required this.ativo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ativo ? SoColor.primaryTint : SoColor.card,
      shape: StadiumBorder(
        side: ativo ? BorderSide.none : const BorderSide(color: SoColor.border),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Text(
            rotulo,
            style: _estilo(
              12,
              peso: ativo ? FontWeight.w600 : FontWeight.w500,
              cor: ativo ? SoColor.primary : SoColor.ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// Link laranja com ícone ("✎ Prospect sem cadastro — digitar nome").
class _Link extends StatelessWidget {
  final IconData icon;
  final String texto;
  final VoidCallback onTap;

  const _Link({required this.icon, required this.texto, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SoRadius.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: SoColor.primary),
              const Gap(6),
              // Flexible: com a fonte do sistema aumentada o texto quebra em
              // vez de estourar a linha.
              Flexible(
                child: Text(
                  texto,
                  style:
                      _estilo(13, peso: FontWeight.w600, cor: SoColor.primary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Linha "Selecionar da carteira": bolha, título e seta. Tracejada enquanto
/// está vazia; com cliente vira borda cheia.
class _LinhaEscolha extends StatelessWidget {
  final IconData icon;
  final String titulo;
  final String? subtitulo;
  final bool tracejada;
  final bool erro;
  final VoidCallback onTap;

  const _LinhaEscolha({
    required this.icon,
    required this.titulo,
    this.subtitulo,
    this.tracejada = false,
    this.erro = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final raio = BorderRadius.circular(SoRadius.sm);
    final corBorda = erro ? SoColor.danger : SoColor.neutral300;

    return CustomPaint(
      painter: tracejada ? _BordaTracejada(corBorda) : null,
      child: Material(
        color: Colors.transparent,
        shape: tracejada
            ? RoundedRectangleBorder(borderRadius: raio)
            : RoundedRectangleBorder(
                borderRadius: raio,
                side: BorderSide(color: erro ? SoColor.danger : SoColor.border),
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
  final Color cor;

  const _BordaTracejada(this.cor);

  @override
  void paint(Canvas canvas, Size size) {
    final caminho = Path()
      ..addRRect(RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(.5),
        const Radius.circular(SoRadius.sm),
      ));
    final tinta = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (final m in caminho.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 7) {
        canvas.drawPath(m.extractPath(d, d + 4), tinta);
      }
    }
  }

  @override
  bool shouldRepaint(_BordaTracejada oldDelegate) => oldDelegate.cor != cor;
}

/// Ícone solto, sem o círculo das ações do `SoHeader` — o design do topo
/// branco mostra o ícone de ajuda assim.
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
