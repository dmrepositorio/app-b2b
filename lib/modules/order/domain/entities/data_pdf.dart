// Package imports:
import 'dart:typed_data';

import 'package:equatable/equatable.dart';

class DataPdf extends Equatable {
  final (String?, Uint8List?) file;

  const DataPdf({
    required this.file,
  });

  @override
  List<Object?> get props => [file];
}
