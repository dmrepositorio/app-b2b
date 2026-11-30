// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';

/// Cliente como a api-b2b devolve em `/customers`.
///
/// Em `/customers/{codparc}` o endereço vem com os nomes de logradouro,
/// bairro e cidade; nas listas vem só a chave.
class B2bCustomer {
  final int codparc;
  final String nome;
  final String? razaoSocial;
  final String? documento;
  final String? email;
  final String? telefone;
  final String? tipoPessoa;
  final String? inscricaoEstadual;
  final bool ativo;
  final int? codvend;
  final B2bAddress? endereco;

  const B2bCustomer({
    required this.codparc,
    required this.nome,
    this.razaoSocial,
    this.documento,
    this.email,
    this.telefone,
    this.tipoPessoa,
    this.inscricaoEstadual,
    this.ativo = true,
    this.codvend,
    this.endereco,
  });

  factory B2bCustomer.fromJson(Map<String, dynamic> json) {
    final endereco = json['endereco'];

    return B2bCustomer(
      codparc: int.parse(json['codparc'].toString()),
      nome: (json['nomeparc'] ?? json['razaosocial'] ?? '').toString(),
      razaoSocial: json['razaosocial'],
      documento: json['cgc_cpf'],
      email: json['email'],
      telefone: json['telefone'],
      tipoPessoa: json['tippessoa'],
      inscricaoEstadual: json['identinscestad'],
      ativo: json['ativo'] != false,
      codvend: json['codvend'] == null
          ? null
          : int.tryParse(json['codvend'].toString()),
      endereco: endereco is Map<String, dynamic> && endereco['cep'] != null
          ? B2bAddress.fromJson(endereco)
          : null,
    );
  }
}

/// Endereço resolvido a partir do CEP.
///
/// `numero` e `complemento` só vêm no cliente — na consulta de CEP o que se
/// resolve é a rua, não a casa.
class B2bAddress {
  final String cep;
  final String? logradouro;
  final String? bairro;
  final String? cidade;
  final String? uf;
  final String? numero;
  final String? complemento;

  const B2bAddress({
    required this.cep,
    this.logradouro,
    this.bairro,
    this.cidade,
    this.uf,
    this.numero,
    this.complemento,
  });

  factory B2bAddress.fromJson(Map<String, dynamic> json) {
    return B2bAddress(
      cep: json['cep'].toString(),
      logradouro: json['logradouro'],
      bairro: json['bairro'],
      cidade: json['cidade'],
      uf: json['uf']?.toString(),
      numero: json['numend']?.toString(),
      complemento: json['complemento'],
    );
  }

  String get resumo => [
        if (logradouro != null && logradouro!.isNotEmpty) logradouro,
        if (bairro != null && bairro!.isNotEmpty) bairro,
        if (cidade != null && cidade!.isNotEmpty)
          uf != null ? '$cidade/$uf' : cidade,
      ].join(' • ');
}

/// Página retornada por `GET /customers/lista`.
class B2bCustomerPage {
  final List<B2bCustomer> items;
  final int total;
  final int pagina;
  final int limit;
  final int totalPaginas;

  const B2bCustomerPage({
    required this.items,
    required this.total,
    required this.pagina,
    required this.limit,
    required this.totalPaginas,
  });

  bool get temMais => pagina < totalPaginas;
}

/// Acesso aos endpoints de cliente da api-b2b.
///
/// Não usa o CustomerRemoteDataSource porque aquele fala o contrato da API
/// antiga (payload com address_id/neighborhood_id/city_id e as flags AD_).
class CustomerB2bDatasource {
  final RestClient restClient;

  const CustomerB2bDatasource({required this.restClient});

  /// Listagem e busca paginada da carteira (`GET /customers/lista`), com
  /// contagem total, filtros e ordenação aplicados no ERP.
  Future<B2bCustomerPage> list({
    String? search,
    String ativo = 'todos',
    String? tipo,
    bool comEmail = false,
    String ordem = 'az',
    int pagina = 1,
    int limit = 50,
  }) async {
    final termo = search?.trim() ?? '';
    final response = await restClient.get(
      '/customers/lista',
      queryParameters: {
        'ativo': ativo,
        'ordem': ordem,
        'pagina': pagina,
        'limit': limit,
        if (termo.isNotEmpty) 'search': termo,
        if (tipo != null) 'tipo': tipo,
        if (comEmail) 'com_email': 'true',
      },
    ) as Map<String, dynamic>;

    final items = _parseList(response['items'] as List? ?? const []);
    final total = int.tryParse('${response['total']}') ?? items.length;
    final pag = int.tryParse('${response['pagina']}') ?? pagina;
    final lim = int.tryParse('${response['limit']}') ?? limit;
    final totalPaginas = int.tryParse('${response['total_paginas']}') ?? 1;

    return B2bCustomerPage(
      items: items,
      total: total,
      pagina: pag,
      limit: lim,
      totalPaginas: totalPaginas,
    );
  }

  /// Busca por código, CNPJ/CPF ou razão social. Lança ServerException
  /// com "Cliente não encontrado" quando não há resultado (404 da API).
  Future<List<B2bCustomer>> search(
    String term, {
    String? ativo,
    int? limit,
    int? pagina,
  }) async {
    final response = await restClient.get(
      '/customers',
      queryParameters: {
        'search': term,
        if (ativo != null) 'ativo': ativo,
        if (limit != null) 'limit': limit,
        if (pagina != null) 'pagina': pagina,
      },
    );

    return _parseList(response);
  }

  /// Clientes da carteira do vendedor (`GET /customers/seller/:codvend`).
  Future<List<B2bCustomer>> bySeller(
    int codvend, {
    int? limit,
    int? pagina,
    String? ativo,
    bool propria = false,
  }) async {
    return _parseList(
      await restClient.get(
        '/customers/seller/$codvend',
        queryParameters: {
          if (limit != null) 'limit': limit,
          if (pagina != null) 'pagina': pagina,
          if (ativo != null) 'ativo': ativo,
          if (propria) 'propria': 'true',
        },
      ),
    );
  }

  List<B2bCustomer> _parseList(dynamic response) => (response as List)
      .map((e) => B2bCustomer.fromJson(e as Map<String, dynamic>))
      .toList();

  /// Um cliente pelo código, com o endereço completo.
  Future<B2bCustomer> byId(int codparc) async {
    final response = await restClient.get('/customers/$codparc');

    return B2bCustomer.fromJson(response as Map<String, dynamic>);
  }

  /// Altera contato e endereço. CNPJ/CPF e tipo de pessoa não são alteráveis:
  /// a API recusa (412) se forem enviados.
  ///
  /// Só os campos informados vão no corpo — o que não for enviado fica como
  /// está no ERP.
  Future<B2bCustomer> update({
    required int codparc,
    String? name,
    String? corporateName,
    String? email,
    String? phone,
    String? postalCode,
    String? addressNumber,
    String? complement,
    double? latitude,
    double? longitude,
  }) async {
    final response = await restClient.put(
      '/customers/$codparc',
      body: {
        if (name != null) 'name': name,
        if (corporateName != null) 'corporate_name': corporateName,
        if (email != null) 'email': email,
        if (phone != null) 'phone': phone.replaceAll(RegExp(r'\D'), ''),
        if (postalCode != null)
          'postal_code': postalCode.replaceAll(RegExp(r'\D'), ''),
        if (addressNumber != null) 'address_number': addressNumber,
        if (complement != null) 'complement': complement,
        if (latitude != null && longitude != null) ...{
          'latitude': latitude,
          'longitude': longitude,
        },
      },
    );

    return B2bCustomer.fromJson(response as Map<String, dynamic>);
  }

  Future<B2bAddress> lookupCep(String cep) async {
    final digits = cep.replaceAll(RegExp(r'\D'), '');
    final response = await restClient.get('/customers/cep/$digits');

    return B2bAddress.fromJson(response as Map<String, dynamic>);
  }

  Future<B2bCustomer> create({
    required String name,
    String? corporateName,
    required String document,
    required String personType,
    String? email,
    String? phone,
    required String postalCode,
    String? addressNumber,
    String? complement,
    String? stateRegistration,
    int? sellerId,
  }) async {
    final response = await restClient.post(
      '/customers',
      body: {
        'name': name,
        if (corporateName != null && corporateName.isNotEmpty)
          'corporate_name': corporateName,
        'document': document.replaceAll(RegExp(r'\D'), ''),
        'person_type': personType,
        if (email != null && email.isNotEmpty) 'email': email,
        if (phone != null && phone.isNotEmpty)
          'phone': phone.replaceAll(RegExp(r'\D'), ''),
        'postal_code': postalCode.replaceAll(RegExp(r'\D'), ''),
        if (addressNumber != null && addressNumber.isNotEmpty)
          'address_number': addressNumber,
        if (complement != null && complement.isNotEmpty)
          'complement': complement,
        if (stateRegistration != null && stateRegistration.isNotEmpty)
          'state_registration': stateRegistration,
        if (sellerId != null) 'seller_id': sellerId,
      },
    );

    return B2bCustomer.fromJson(response as Map<String, dynamic>);
  }
}
