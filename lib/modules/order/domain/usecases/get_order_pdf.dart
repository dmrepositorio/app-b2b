// Package imports:
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/entities/data_pdf.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';

class GetOrderPdf extends UseCase<DataPdf, GetOrderPdfParams> {
  final OrderRepository repository;

  GetOrderPdf({required this.repository});

  @override
  Future<Either<Failure, DataPdf>> call(GetOrderPdfParams params) async {
    return await repository.getOrderPdf(orderId: params.orderId);
  }
}

class GetOrderPdfParams {
  final int orderId;

  GetOrderPdfParams({required this.orderId});
}
