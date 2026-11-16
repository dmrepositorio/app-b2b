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

/// Um check-in do vendedor, como a API devolve (`GET /checkins/seller/:id`).
class MeuCheckin {
  final int codchk;
  final int codparc;
  final String? nomeparc;
  final DateTime? registradoEm;
  final int? distanciaMetros;
  final bool validado;
  final String? justificativa;

  const MeuCheckin({
    required this.codchk,
    required this.codparc,
    this.nomeparc,
    this.registradoEm,
    this.distanciaMetros,
    this.validado = false,
    this.justificativa,
  });

  factory MeuCheckin.fromJson(Map<String, dynamic> j) => MeuCheckin(
        codchk: int.tryParse('${j['codchk']}') ?? 0,
        codparc: int.tryParse('${j['codparc']}') ?? 0,
        nomeparc: j['nomeparc']?.toString().trim(),
        registradoEm: DateTime.tryParse('${j['registrado_em']}'),
        distanciaMetros: int.tryParse('${j['distancia_metros']}'),
        validado: j['validado'] == true,
        justificativa: j['justificativa']?.toString().trim(),
      );
}

/// Os check-ins que o vendedor fez, do mais recente para o mais antigo.
/// Vem do ERP (AD_CHECKINB2B), então mostra também os de outro aparelho.
class MeusCheckinsPage extends StatefulWidget {
  final int codvend;
  final RestClient? restClient;

  const MeusCheckinsPage({super.key, required this.codvend, this.restClient});

  @override
  State<MeusCheckinsPage> createState() => _MeusCheckinsPageState();
}

class _MeusCheckinsPageState extends State<MeusCheckinsPage> {
  late final RestClient _api = widget.restClient ?? getIt<RestClient>();

  List<MeuCheckin> _lista = [];
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      final resposta = await _api.get(
        '/checkins/seller/${widget.codvend}',
        queryParameters: {'limit': 200},
      );
      final lista = (resposta as List)
          .map((e) => MeuCheckin.fromJson(e as Map<String, dynamic>))
          .toList();
      if (!mounted) return;
      setState(() => _lista = lista);
    } on ServerException catch (e) {
      if (mounted) setState(() => _erro = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _erro =
            'Não foi possível carregar os check-ins. Confira a internet.');
      }
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final showBack = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: SoColor.background,
      appBar: SoHeader(
        title: 'Meus check-ins',
        showBack: showBack,
        onBack: () => Navigator.of(context).pop(),
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _carregar,
              child: _erro != null
                  ? _Aviso(texto: _erro!)
                  : _lista.isEmpty
                      ? const _Aviso(texto: 'Nenhum check-in registrado ainda.')
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                          itemCount: _lista.length,
                          separatorBuilder: (_, __) => const Gap(10),
                          itemBuilder: (_, i) => _Linha(checkin: _lista[i]),
                        ),
            ),
    );
  }
}

class _Linha extends StatelessWidget {
  final MeuCheckin checkin;

  const _Linha({required this.checkin});

  String _distancia(int metros) => metros >= 1000
      ? '${(metros / 1000).toStringAsFixed(1).replaceAll('.', ',')} km'
      : '$metros m';

  @override
  Widget build(BuildContext context) {
    final c = checkin;
    final quando = c.registradoEm == null
        ? '—'
        : DateFormat("dd/MM/yyyy 'às' HH:mm").format(c.registradoEm!);

    return SoCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  (c.nomeparc?.isNotEmpty ?? false)
                      ? c.nomeparc!
                      : 'Cliente ${c.codparc}',
                  style: const TextStyle(
                    fontFamily: soFontFamily,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: SoColor.ink,
                  ),
                ),
              ),
              const Gap(8),
              c.validado
                  ? const SoBadge(
                      label: 'No local',
                      background: Color(0xFFE3F4EA),
                      foreground: SoColor.success,
                    )
                  : const SoBadge(
                      label: 'Justificado',
                      background: SoColor.warningTint,
                      foreground: SoColor.warning,
                    ),
            ],
          ),
          const Gap(4),
          Text(
            [
              quando,
              'Cód. ${c.codparc}',
              if (c.distanciaMetros != null)
                '${_distancia(c.distanciaMetros!)} do cliente',
            ].join('  ·  '),
            style: const TextStyle(
              fontFamily: soFontFamily,
              fontSize: 13,
              color: SoColor.muted,
            ),
          ),
          if (c.justificativa?.isNotEmpty ?? false) ...[
            const Gap(6),
            Text(
              c.justificativa!,
              style: const TextStyle(
                fontFamily: soFontFamily,
                fontSize: 13,
                color: SoColor.inkSoft,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Aviso extends StatelessWidget {
  final String texto;

  const _Aviso({required this.texto});

  @override
  Widget build(BuildContext context) {
    // ListView para o puxar-para-atualizar funcionar mesmo sem itens.
    return ListView(
      padding: const EdgeInsets.all(32),
      children: [
        Text(
          texto,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: soFontFamily,
            fontSize: 14,
            color: SoColor.muted,
          ),
        ),
      ],
    );
  }
}
