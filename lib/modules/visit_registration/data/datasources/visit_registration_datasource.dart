// Package imports:
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';

/// As regiões do formulário, na mesma ordem e grafia da API.
const kRegioes = [
  'CENTRO OESTE GOIANO',
  'ENTORNO DF',
  'NORDESTE GOIANO',
  'NORTE GOIANO',
  'CENTRO NORTE GOIANO',
  'OESTE GOIANO',
  'SUL GOIANO',
  'ENTORNO DE GOIÁS',
  'SUDESTE GOIANO',
];

/// Máximo de fotos por ficha — o mesmo teto do `FilesInterceptor` na API.
const kMaxFotos = 10;

enum TipoCadastro {
  novo('novo', 'Novo'),
  inativo('inativo', 'Inativo'),
  ativo('ativo', 'Ativo');

  final String value;
  final String label;

  const TipoCadastro(this.value, this.label);

  static TipoCadastro fromValue(String? value) => TipoCadastro.values.firstWhere(
        (t) => t.value == value,
        orElse: () => TipoCadastro.novo,
      );
}

class VisitRegistrationFoto {
  final int id;
  final String url;

  const VisitRegistrationFoto({required this.id, required this.url});

  factory VisitRegistrationFoto.fromJson(Map<String, dynamic> json) {
    return VisitRegistrationFoto(
      id: int.parse(json['id'].toString()),
      url: json['url'].toString(),
    );
  }
}

/// Ficha de cliente levantada em visita. Vive só no Postgres da API B2B.
class VisitRegistration {
  final int id;
  final String sellerName;
  final String codigoCliente;
  final String regiao;
  final String cidade;

  /// Só dígitos, como a API guarda.
  final String cnpj;
  final String telefoneFixo;
  final String celular;
  final String email;
  final String responsavelFinanceiro;
  final TipoCadastro tipoCadastro;
  final bool contratoSocial;
  final String observacoes;

  /// Sempre em horário local — a API troca em UTC.
  final DateTime createdAt;
  final List<VisitRegistrationFoto> fotos;

  const VisitRegistration({
    required this.id,
    required this.sellerName,
    required this.codigoCliente,
    required this.regiao,
    required this.cidade,
    required this.cnpj,
    required this.telefoneFixo,
    required this.celular,
    required this.email,
    required this.responsavelFinanceiro,
    required this.tipoCadastro,
    required this.contratoSocial,
    required this.observacoes,
    required this.createdAt,
    required this.fotos,
  });

  factory VisitRegistration.fromJson(Map<String, dynamic> json) {
    return VisitRegistration(
      id: int.parse(json['id'].toString()),
      sellerName: json['seller_name']?.toString() ?? '',
      codigoCliente: json['codigo_cliente']?.toString() ?? '',
      regiao: json['regiao']?.toString() ?? '',
      cidade: json['cidade']?.toString() ?? '',
      cnpj: json['cnpj']?.toString() ?? '',
      telefoneFixo: json['telefone_fixo']?.toString() ?? '',
      celular: json['celular']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      responsavelFinanceiro: json['responsavel_financeiro']?.toString() ?? '',
      tipoCadastro: TipoCadastro.fromValue(json['tipo_cadastro']?.toString()),
      contratoSocial: json['contrato_social'] == true,
      observacoes: json['observacoes']?.toString() ?? '',
      createdAt:
          DateTime.parse(json['created_at'].toString()).toLocal(),
      fotos: ((json['fotos'] as List?) ?? [])
          .map((e) => VisitRegistrationFoto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class VisitRegistrationDatasource {
  final RestClient restClient;

  const VisitRegistrationDatasource({required this.restClient});

  Future<List<VisitRegistration>> bySeller(int sellerCode) async {
    final response = await restClient.get(
      '/visit-registrations',
      queryParameters: {'seller_code': sellerCode},
    );

    return (response as List)
        .map((e) => VisitRegistration.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<VisitRegistration> create({
    required int sellerCode,
    required String sellerName,
    required String codigoCliente,
    required String regiao,
    required String cidade,
    required String cnpj,
    required String telefoneFixo,
    required String celular,
    required String email,
    required String responsavelFinanceiro,
    required TipoCadastro tipoCadastro,
    required bool contratoSocial,
    required String observacoes,
    required List<XFile> fotos,
  }) async {
    final form = FormData();

    form.fields.addAll([
      MapEntry('seller_code', sellerCode.toString()),
      MapEntry('seller_name', sellerName),
      MapEntry('codigo_cliente', codigoCliente),
      MapEntry('regiao', regiao),
      MapEntry('cidade', cidade),
      MapEntry('cnpj', cnpj),
      MapEntry('telefone_fixo', telefoneFixo),
      MapEntry('celular', celular),
      MapEntry('email', email),
      MapEntry('responsavel_financeiro', responsavelFinanceiro),
      MapEntry('tipo_cadastro', tipoCadastro.value),
      MapEntry('contrato_social', contratoSocial.toString()),
      MapEntry('observacoes', observacoes),
    ]);

    // Uma entrada por foto, todas com a chave `fotos` — é o nome que o
    // FilesInterceptor espera. Montado à mão em vez de FormData.fromMap para
    // não depender do ListFormat padrão do Dio.
    for (final foto in fotos) {
      form.files.add(MapEntry('fotos', await _multipart(foto)));
    }

    final response = await restClient.post('/visit-registrations', body: form);

    return VisitRegistration.fromJson(response as Map<String, dynamic>);
  }

  Future<MultipartFile> _multipart(XFile foto) async {
    final png = foto.path.toLowerCase().endsWith('.png');

    return MultipartFile.fromFile(
      foto.path,
      filename: foto.name,
      // Sem isso o Dio manda application/octet-stream e a API recusa.
      contentType: DioMediaType('image', png ? 'png' : 'jpeg'),
    );
  }
}
