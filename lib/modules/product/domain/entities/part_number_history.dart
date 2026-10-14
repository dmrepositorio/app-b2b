// Package imports:
import 'package:equatable/equatable.dart';

class PartNumberHistory extends Equatable {
  final String manufacturer;
  final String partNumber;

  const PartNumberHistory({
    required this.manufacturer,
    required this.partNumber,
  });

  @override
  List<Object?> get props => [manufacturer, partNumber];
}
