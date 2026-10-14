// Package imports:
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/modules/company/domain/entities/company.dart';

abstract interface class CompanySelectorState extends Equatable {}

class CompanySelectorInitial extends CompanySelectorState {
  @override
  List<Object> get props => [];
}

class CompanySelectorLoading extends CompanySelectorState {
  final Company? lastSelectedCompany;

  CompanySelectorLoading({
    this.lastSelectedCompany,
  });

  @override
  List<Object?> get props => [
        lastSelectedCompany,
      ];
}

class CompanySelectorLoaded extends CompanySelectorState {
  final List<Company> companies;
  final Company? selectedCompany;

  CompanySelectorLoaded({
    required this.companies,
    this.selectedCompany,
  });

  @override
  List<Object?> get props => [
        companies,
        selectedCompany,
      ];
}

class CompanySelectorError extends CompanySelectorState {
  final String message;

  CompanySelectorError({
    required this.message,
  });

  @override
  List<Object> get props => [message];
}
