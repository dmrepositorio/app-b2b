import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/modules/auth/presentation/bloc/sign_up/sign_up_states.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/retrieve_customer.dart';
import 'package:bloc/bloc.dart';

class SignUpCubit extends Cubit<SignUpState> {
  late final RetrieveCustomer _retrieveCustomer;

  SignUpCubit({
    required RetrieveCustomer retrieveCustomer,
  }) : super(SignUpInitial()) {
    _retrieveCustomer = retrieveCustomer;
  }

  Customer? get customer =>
      _retrieveCustomer.call(NoParams()).getOrElse(() => null);
}
