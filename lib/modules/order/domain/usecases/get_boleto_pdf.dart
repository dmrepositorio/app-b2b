// Package imports:
import 'package:app_jspecas/modules/order/domain/entities/data_pdf.dart';
import 'package:dartz/dartz.dart' show Either;

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';

class GetBoletoPdf extends UseCase<DataPdf, GetBoletoPdfParams> {
  final OrderRepository repository;

  GetBoletoPdf({required this.repository});

  @override
  Future<Either<Failure, DataPdf>> call(GetBoletoPdfParams params) async {
    return await repository.getBoletoPdf(
      url: params.urlDownload,
      orderId: params.orderId,
    );
  }
}

class GetBoletoPdfParams {
  final String urlDownload;
  final int orderId;

  GetBoletoPdfParams({
    required this.urlDownload,
    required this.orderId,
  });
}
