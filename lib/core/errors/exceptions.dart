// Package imports:
import 'package:equatable/equatable.dart';

class ServerException extends Equatable implements Exception {
  final int statusCode;
  final String title;
  final String message;
  final String? traceId;
  final bool show;
  final String? path;

  const ServerException({
    required this.statusCode,
    required this.title,
    required this.message,
    this.show = true,
    this.traceId,
    this.path,
  });

  /// Indica falha de transporte/rede sem resposta HTTP do servidor.
  bool get isNetworkError => statusCode == 0;

  @override
  List<Object?> get props => [
        statusCode,
        title,
        message,
        traceId,
        show,
        path,
      ];

  @override
  String toString() {
    final rota = path;
    if (rota != null && rota.isNotEmpty) {
      return 'ServerException(statusCode: $statusCode, rota: $rota, title: $title)';
    }
    return 'ServerException(statusCode: $statusCode, title: $title)';
  }
}

class CacheException extends Equatable implements Exception {
  final String title;
  final String message;
  final String? traceId;
  final bool show;

  const CacheException({
    required this.title,
    required this.message,
    this.show = true,
    this.traceId,
  });

  @override
  List<Object?> get props => [
        title,
        message,
        show,
        traceId,
      ];
}
