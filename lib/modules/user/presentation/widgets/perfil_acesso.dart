import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/modules/auth/data/datasources/local_auth_datasource.dart';
import 'package:app_jspecas/modules/user/data/datasources/perfil_datasource.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// E-mail e senha do vendedor, gravados no ERP (TSIUSU) pela API.
///
/// A senha é a mesma do Sankhya: muda aqui, na web e no ERP. A política de
/// senha é do Sankhya e a recusa aparece com o texto dele.
class PerfilAcesso extends StatefulWidget {
  final String? emailAtual;
  final PerfilDatasource? datasource;

  const PerfilAcesso({super.key, this.emailAtual, this.datasource});

  @override
  State<PerfilAcesso> createState() => _PerfilAcessoState();
}

class _PerfilAcessoState extends State<PerfilAcesso> {
  late final PerfilDatasource _datasource;
  late final TextEditingController _email;
  final _senhaAtual = TextEditingController();
  final _senhaNova = TextEditingController();
  final _senhaConfirma = TextEditingController();

  String _emailSalvo = '';
  bool _salvandoEmail = false;
  bool _salvandoSenha = false;

  @override
  void initState() {
    super.initState();
    _datasource =
        widget.datasource ?? PerfilDatasource(restClient: getIt<RestClient>());
    _emailSalvo = widget.emailAtual?.trim() ?? '';
    _email = TextEditingController(text: _emailSalvo);
  }

  @override
  void dispose() {
    _email.dispose();
    _senhaAtual.dispose();
    _senhaNova.dispose();
    _senhaConfirma.dispose();
    super.dispose();
  }

  void _toast(String mensagem) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(mensagem), behavior: SnackBarBehavior.floating),
      );
  }

  Future<void> _salvarEmail() async {
    final email = _email.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      _toast('Informe um e-mail válido.');
      return;
    }

    setState(() => _salvandoEmail = true);
    try {
      final gravado = await _datasource.alterarEmail(email: email);

      // O usuário em cache é o que o resto do app mostra até o próximo login.
      final local = getIt<LocalAuthDatasource>();
      final usuario = local.getUser();
      if (usuario != null) {
        await local.cacheUser(user: usuario.copyWith(email: gravado));
      }

      if (!mounted) return;
      setState(() {
        _emailSalvo = gravado;
        _email.text = gravado;
      });
      _toast('E-mail alterado no ERP.');
    } on ServerException catch (e) {
      if (mounted) _toast(e.message);
    } catch (_) {
      if (mounted) _toast('Não foi possível alterar o e-mail.');
    } finally {
      if (mounted) setState(() => _salvandoEmail = false);
    }
  }

  Future<void> _salvarSenha() async {
    final atual = _senhaAtual.text;
    final nova = _senhaNova.text;

    if (atual.isEmpty || nova.isEmpty) {
      _toast('Preencha a senha atual e a nova.');
      return;
    }
    if (nova != _senhaConfirma.text) {
      _toast('A confirmação não confere com a nova senha.');
      return;
    }

    setState(() => _salvandoSenha = true);
    try {
      await _datasource.alterarSenha(atual: atual, nova: nova);
      if (!mounted) return;
      _senhaAtual.clear();
      _senhaNova.clear();
      _senhaConfirma.clear();
      _toast('Senha alterada. Use a nova no próximo login, no app, na web e no ERP.');
    } on ServerException catch (e) {
      if (mounted) _toast(e.message);
    } catch (_) {
      if (mounted) _toast('Não foi possível alterar a senha.');
    } finally {
      if (mounted) setState(() => _salvandoSenha = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SoSectionLabel('E-mail'),
        const Gap(12),
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          decoration: soInputDecoration(label: 'E-mail'),
          onChanged: (_) => setState(() {}),
        ),
        const Gap(12),
        Align(
          alignment: Alignment.centerRight,
          child: SoButton(
            label: 'Salvar e-mail',
            height: 44,
            loading: _salvandoEmail,
            onPressed: _email.text.trim().toLowerCase() ==
                    _emailSalvo.toLowerCase()
                ? null
                : _salvarEmail,
          ),
        ),
        const Gap(24),
        const SoSectionLabel('Alterar senha'),
        const Gap(8),
        const Text(
          'É a mesma senha do ERP. Mínimo de 6 caracteres, com pelo menos '
          '2 números e sem sequências como 1234.',
          style: TextStyle(color: SoColor.muted, fontSize: 13),
        ),
        const Gap(12),
        TextField(
          controller: _senhaAtual,
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
          decoration: soInputDecoration(label: 'Senha atual'),
        ),
        const Gap(12),
        TextField(
          controller: _senhaNova,
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
          decoration: soInputDecoration(label: 'Nova senha'),
        ),
        const Gap(12),
        TextField(
          controller: _senhaConfirma,
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
          decoration: soInputDecoration(label: 'Confirmar nova senha'),
        ),
        const Gap(12),
        Align(
          alignment: Alignment.centerRight,
          child: SoButton(
            label: 'Alterar senha',
            height: 44,
            loading: _salvandoSenha,
            onPressed: _salvarSenha,
          ),
        ),
      ],
    );
  }
}
