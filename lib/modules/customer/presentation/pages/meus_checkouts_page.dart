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

/// Um check-out do vendedor (`GET /checkouts/seller/:id`).
class MeuCheckout {
  final int id;
  final int codparc;
  final String? nomeparc;
  final String? cidade;
  final DateTime? registradoEm;
  final String observacao;

  const MeuCheckout({
    required this.id,
    required this.codparc,
    this.nomeparc,
    this.cidade,
    this.registradoEm,
    this.observacao = '',
  });

  factory MeuCheckout.fromJson(Map<String, dynamic> j) => MeuCheckout(
        id: int.tryParse('${j['id']}') ?? 0,
        codparc: int.tryParse('${j['codparc']}') ?? 0,
        nomeparc: j['nomeparc']?.toString().trim(),
        cidade: j['cliente_cidade']?.toString().trim(),
        registradoEm: DateTime.tryParse('${j['registrado_em']}')?.toLocal(),
        observacao: j['observacao']?.toString().trim() ?? '',
      );
}

/// Os check-outs que o vendedor registrou, do mais recente para o mais antigo.
class MeusCheckoutsPage extends StatefulWidget {
  final int codvend;
  final RestClient? restClient;

  const MeusCheckoutsPage({super.key, required this.codvend, this.restClient});

  @override
  State<MeusCheckoutsPage> createState() => _MeusCheckoutsPageState();
}

class _MeusCheckoutsPageState extends State<MeusCheckoutsPage> {
  late final RestClient _api = widget.restClient ?? getIt<RestClient>();

  List<MeuCheckout> _lista = [];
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
        '/checkouts/seller/${widget.codvend}',
        queryParameters: {'limit': 200},
      );
      final lista = (resposta as List)
          .map((e) => MeuCheckout.fromJson(e as Map<String, dynamic>))
          .toList();
      if (!mounted) return;
      setState(() => _lista = lista);
    } on ServerException catch (e) {
      if (mounted) setState(() => _erro = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _erro =
            'Não foi possível carregar os check-outs. Confira a internet.');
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
        title: 'Meus check-outs',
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
                      ? const _Aviso(texto: 'Nenhum check-out registrado ainda.')
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                          itemCount: _lista.length,
                          separatorBuilder: (_, __) => const Gap(10),
                          itemBuilder: (_, i) => _Linha(checkout: _lista[i]),
                        ),
            ),
    );
  }
}

class _Linha extends StatelessWidget {
  final MeuCheckout checkout;

  const _Linha({required this.checkout});

  @override
  Widget build(BuildContext context) {
    final c = checkout;
    final quando = c.registradoEm == null
        ? '—'
        : DateFormat("dd/MM/yyyy 'às' HH:mm").format(c.registradoEm!);

    return SoCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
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
          const Gap(4),
          Text(
            [
              quando,
              'Cód. ${c.codparc}',
              if (c.cidade?.isNotEmpty ?? false) c.cidade!,
            ].join('  ·  '),
            style: const TextStyle(
              fontFamily: soFontFamily,
              fontSize: 13,
              color: SoColor.muted,
            ),
          ),
          if (c.observacao.isNotEmpty) ...[
            const Gap(6),
            Text(
              c.observacao,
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
