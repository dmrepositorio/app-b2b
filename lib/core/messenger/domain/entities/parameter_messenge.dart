import 'package:equatable/equatable.dart';

class ParameterMessenge extends Equatable {
  final String type;
  final String text;
  final String? payload;
  final String? currency;
  final String? dateTime;

  const ParameterMessenge({
    required this.type,
    required this.text,
    this.payload,
    this.currency,
    this.dateTime,
  });

  @override
  List<Object?> get props => [type, text, payload, currency, dateTime];
}
