// Package imports:
import 'package:equatable/equatable.dart';

class BaseConfig extends Equatable {
  final bool isFirstAccess;

  const BaseConfig({
    required this.isFirstAccess,
  });

  @override
  List<Object> get props => [
        isFirstAccess,
      ];
}
