// Package imports:
import 'package:app_jspecas/modules/order/domain/entities/data_pdf.dart';
import 'package:dartz/dartz.dart' show Either;

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';

class GetNfePdf extends UseCase<DataPdf, GetNfePdfParams> {
  final OrderRepository repository;

  GetNfePdf({required this.repository});

  @override
  Future<Either<Failure, DataPdf>> call(GetNfePdfParams params) async {
    return await repository.getNfePdf(
      nfeId: params.nfeId,
    );
  }
}

class GetNfePdfParams {
  final num nfeId;

  GetNfePdfParams({
    required this.nfeId,
  });
}
