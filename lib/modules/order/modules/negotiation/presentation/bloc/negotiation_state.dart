import 'package:app_jspecas/modules/order/modules/negotiation/presentation/widgets/negotiation_choice_card.dart';
import 'package:equatable/equatable.dart';

abstract interface class NegotiationState extends Equatable {}

class NegotiationInitial extends NegotiationState {
  @override
  List<Object> get props => [];
}

class NegotiationLoading extends NegotiationState {
  final List<NegotiationChoice> oldNegotiations;

  NegotiationLoading({
    this.oldNegotiations = const [],
  });
  @override
  List<Object> get props => [oldNegotiations];
}

class NegotiationLoaded extends NegotiationState {
  final List<NegotiationChoice> negotiations;

  NegotiationLoaded({
    this.negotiations = const [],
  });

  @override
  List<Object> get props => [
        negotiations,
      ];
}

class NegotiationError extends NegotiationState {
  final String message;

  NegotiationError({
    required this.message,
  });

  @override
  List<Object> get props => [
        message,
      ];
}

class NegotiationWarning extends NegotiationState {
  final String message;

  NegotiationWarning({
    required this.message,
  });

  @override
  List<Object> get props => [
        message,
      ];
}

class NegotiationEmpty extends NegotiationState {
  @override
  List<Object> get props => [];
}
