// Package imports:
import 'dart:typed_data';

// Project imports:
import 'package:app_jspecas/modules/order/domain/entities/data_pdf.dart';

class DataPdfModel extends DataPdf {
  const DataPdfModel({
    required (String?, Uint8List?) file,
  }) : super(
          file: file,
        );

  factory DataPdfModel.fromJson({required Map<String, dynamic> json}) {
    return DataPdfModel(
      file: ((json['file']), null),
    );
  }

  factory DataPdfModel.fromEntity({required DataPdf orderPdf}) {
    return DataPdfModel(
      file: orderPdf.file,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'file': file,
    };
  }
}
