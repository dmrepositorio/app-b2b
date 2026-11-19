// Package imports:
import 'package:dio/dio.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/modules/customer/data/datasources/checkin_local_datasource.dart';

/// O que aconteceu ao tentar o check-in.
class CheckinResultado {
  final bool registrado;
  final bool validado;
  final double? distanciaMetros;

  /// Preenchido quando não deu para registrar. É o texto que a tela mostra.
  final String? erro;

  /// A recusa é por distância, então justificar resolve. Diferente de "GPS
  /// desligado", onde justificar não adianta.
  final bool podeJustificar;

  /// A foto batida nesta tentativa. Volta para a tela guardar: se o servidor
  /// recusar por distância, o vendedor escreve o motivo e tenta de novo sem
  /// ter que fotografar a fachada outra vez.
  final XFile? foto;

  const CheckinResultado({
    required this.registrado,
    this.validado = false,
    this.distanciaMetros,
    this.erro,
    this.podeJustificar = false,
    this.foto,
  });
}

/// Check-in de visita: lê o GPS, bate a foto da fachada e manda para a API
/// decidir.
///
/// Quem confere é o servidor, a cada visita: ele resolve o endereço do cliente
/// no momento do check-in e compara com o GPS. É o único jeito de a regra não
/// depender do que está guardado no aparelho — e por isso o check-in exige
/// internet, diferente do resto do app.
class CheckinService {
  final RestClient restClient;
  final CheckinLocalDatasource local;

  CheckinService({
    required this.restClient,
    CheckinLocalDatasource? local,
  }) : local = local ?? CheckinLocalDatasource();

  /// Tenta registrar. Sem `justificativa`, o servidor recusa fora do raio.
  ///
  /// `foto` só é passada na repetição, quando a tela já tem a fachada batida
  /// da tentativa anterior. Na primeira vez a câmera abre aqui.
  Future<CheckinResultado> registrar({
    required int codparc,
    required int codvend,
    String? justificativa,
    XFile? foto,
  }) async {
    // GPS antes da câmera de propósito: descobrir que o GPS está desligado
    // depois de fotografar a fachada seria trabalho jogado fora.
    final posicao = await posicaoAtual();

    if (posicao == null) {
      return const CheckinResultado(
        registrado: false,
        erro: 'Ligue o GPS e permita o acesso à localização para registrar '
            'a visita.',
      );
    }

    final fachada = foto ?? await tirarFoto();

    if (fachada == null) {
      return const CheckinResultado(
        registrado: false,
        erro: 'É preciso fotografar a fachada do cliente para registrar a '
            'visita.',
      );
    }

    final agora = DateTime.now();

    try {
      final r = await restClient.post('/checkins', body: FormData.fromMap({
        'codparc': codparc,
        'codvend': codvend,
        'latitude': posicao.latitude,
        'longitude': posicao.longitude,
        'registrado_em': agora.toIso8601String(),
        if (justificativa != null && justificativa.trim().isNotEmpty)
          'justificativa': justificativa.trim(),
        'foto': await _multipart(fachada),
      }));

      final resposta = r as Map;
      final validado = resposta['validado'] == true;
      final metros = (resposta['distancia_metros'] as num?)?.toDouble();

      // Guarda no aparelho só para a lista de clientes mostrar a última
      // visita sem ir na rede. O registro que vale é o do ERP.
      await local.registrar(Checkin(
        codparc: codparc,
        codvend: codvend,
        latitude: posicao.latitude,
        longitude: posicao.longitude,
        registradoEm: agora,
        distanciaMetros: metros,
        validado: validado,
        justificativa: justificativa?.trim(),
        sincronizado: true,
      ));

      return CheckinResultado(
        registrado: true,
        validado: validado,
        distanciaMetros: metros,
        foto: fachada,
      );
    } on ServerException catch (e) {
      // O servidor recusou. Distância resolve com justificativa; foto velha ou
      // repetida, não — nesses casos o vendedor tem que bater outra.
      final daFoto = e.message.toLowerCase().contains('foto');

      return CheckinResultado(
        registrado: false,
        podeJustificar: !daFoto,
        erro: e.message,
        foto: daFoto ? null : fachada,
      );
    } catch (_) {
      return CheckinResultado(
        registrado: false,
        erro: 'Sem conexão. O check-in precisa de internet para conferir o '
            'endereço do cliente.',
        foto: fachada,
      );
    }
  }

  /// Abre a câmera. Galeria não entra: a foto tem que ser batida na hora, e
  /// é essa a única forma de escolher a origem no `image_picker`.
  Future<XFile?> tirarFoto() async {
    return ImagePicker().pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.rear,
      // Sem `imageQuality` nem `maxWidth` de propósito: qualquer um dos dois
      // faz o image_picker recodificar a imagem e jogar o EXIF fora — e é o
      // EXIF que prova no servidor que a foto é de agora, não da galeria.
    );
  }

  Future<MultipartFile> _multipart(XFile foto) async {
    final png = foto.path.toLowerCase().endsWith('.png');

    // A foto da câmera vem com 4–10 MB e, com sinal fraco na rua, a conexão
    // caía no meio do envio ("Request aborted" na API). Reduzida a ~1600 px
    // fica com poucas centenas de KB. `keepExif` preserva a data e o GPS que
    // a API confere. Se a compressão falhar, segue a original, como antes.
    if (!png) {
      try {
        final menor = await FlutterImageCompress.compressWithFile(
          foto.path,
          minWidth: 1600,
          minHeight: 1600,
          quality: 80,
          keepExif: true,
        );
        if (menor != null && menor.isNotEmpty) {
          return MultipartFile.fromBytes(
            menor,
            filename: foto.name,
            contentType: DioMediaType('image', 'jpeg'),
          );
        }
      } catch (_) {}
    }

    return MultipartFile.fromFile(
      foto.path,
      filename: foto.name,
      // Sem isso o Dio manda application/octet-stream e a API recusa.
      contentType: DioMediaType('image', png ? 'png' : 'jpeg'),
    );
  }

  /// Traz o histórico do ERP para o aparelho — é o que reaparece depois de
  /// reinstalar o app.
  Future<void> baixarHistorico(int codvend) async {
    final resposta = await restClient.get('/checkins/seller/$codvend');

    final checkins = (resposta as List).map((e) {
      final m = e as Map<String, dynamic>;
      final metros = (m['distancia_metros'] as num?)?.toDouble();

      return Checkin(
        codparc: int.parse(m['codparc'].toString()),
        codvend: int.parse(m['codvend'].toString()),
        latitude: double.tryParse(m['latitude']?.toString() ?? '') ?? 0,
        longitude: double.tryParse(m['longitude']?.toString() ?? '') ?? 0,
        registradoEm:
            DateTime.tryParse(m['registrado_em']?.toString() ?? '') ??
                DateTime.now(),
        distanciaMetros: metros,
        validado: m['validado'] == true,
        justificativa: m['justificativa'],
        sincronizado: true,
      );
    }).toList();

    await local.substituirSincronizados(checkins);
  }

  /// Pública para o "Corrigir endereço" gravar o mesmo GPS no cadastro.
  Future<Position?> posicaoAtual() async {
    if (!await Geolocator.isLocationServiceEnabled()) return null;

    var permissao = await Geolocator.checkPermission();

    if (permissao == LocationPermission.denied) {
      permissao = await Geolocator.requestPermission();
    }

    if (permissao == LocationPermission.denied ||
        permissao == LocationPermission.deniedForever) {
      return null;
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          // Dentro de loja o sinal demora. Sem teto, a tela ficaria parada
          // esperando para sempre.
          timeLimit: Duration(seconds: 20),
        ),
      );
    } catch (_) {
      return null;
    }
  }
}
