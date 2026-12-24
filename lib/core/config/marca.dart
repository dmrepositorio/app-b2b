/// Marca da empresa que usa o app, escolhida na geração (`--dart-define`).
/// Sem nada definido, é a Social. As cores ficam em `SoColor`.
abstract final class Marca {
  /// Nome curto, usado no meio das frases.
  static const nome =
      String.fromEnvironment('MARCA_NOME', defaultValue: 'Social');

  static const nomeCompleto = String.fromEnvironment(
    'MARCA_NOME_COMPLETO',
    defaultValue: 'Social Distribuidora',
  );

  static const frase = String.fromEnvironment(
    'MARCA_FRASE',
    defaultValue: 'Entrega para o varejo em todo o Brasil',
  );

  /// Ramo da empresa, na etiqueta da tela de entrada.
  static const ramo = String.fromEnvironment(
    'MARCA_RAMO',
    defaultValue: 'Peças & Acessórios',
  );

  static const chamada = String.fromEnvironment(
    'MARCA_CHAMADA',
    defaultValue:
        'Carteira de clientes, visitas e pedidos do seu varejo em um só lugar.',
  );

  static const telefone =
      String.fromEnvironment('MARCA_TELEFONE', defaultValue: '0800 595 010');

  /// Número do WhatsApp que recebe pedido de ajuda, só dígitos com o 55.
  static const whatsapp =
      String.fromEnvironment('MARCA_WHATSAPP', defaultValue: '558005950100');

  static const imagem = String.fromEnvironment(
    'MARCA_IMAGEM',
    defaultValue: 'assets/images/social_mark.png',
  );

  /// Logo da barra de busca antiga.
  static const imagemBarra = String.fromEnvironment(
    'MARCA_IMAGEM',
    defaultValue: 'assets/images/primary_logo.png',
  );
}
