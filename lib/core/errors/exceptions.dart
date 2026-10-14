// Package imports:
import 'package:equatable/equatable.dart';

class ServerException extends Equatable implements Exception {
  final int statusCode;
  final String title;
  final String message;
  final String? traceId;
  final bool show;

  const ServerException({
    required this.statusCode,
    required this.title,
    required this.message,
    this.show = true,
    this.traceId,
  });

  @override
  List<Object?> get props => [
        statusCode,
        title,
        message,
        traceId,
        show,
      ];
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
