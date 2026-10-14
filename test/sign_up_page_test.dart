import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/presentation/widgets/chat/chat_button.dart';
import 'package:app_jspecas/modules/address/domain/entities/address.dart';
import 'package:app_jspecas/modules/address/domain/entities/city.dart';
import 'package:app_jspecas/modules/address/domain/entities/federal_unit.dart';
import 'package:app_jspecas/modules/address/domain/entities/neighborhood.dart';
import 'package:app_jspecas/modules/address/domain/entities/street_address.dart';
import 'package:app_jspecas/modules/address/domain/entities/street_address_type.dart';
import 'package:app_jspecas/modules/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:app_jspecas/modules/auth/presentation/bloc/sign_in_states.dart';
import 'package:app_jspecas/modules/auth/presentation/pages/sign_up_page.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_cubit.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_state.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'flow_shot.dart';

class _FakeSignInCubit extends Cubit<SignInState> implements SignInCubit {
  _FakeSignInCubit() : super(SignInInitial());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeMenuCubit extends Cubit<MenuState> implements MenuCubit {
  _FakeMenuCubit() : super(MenuInitial());

  @override
  bool get isFestaDoCaminhoneiroEvent => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Só o que o formulário de cadastro lê; a lógica real não é exercitada.
class _FakeCreatorCubit extends Cubit<CustomerCreatorState>
    implements CustomerCreatorCubit {
  _FakeCreatorCubit() : super(CustomerCreatorInitial());

  void loading() => emit(CustomerCreatorLoading());

  var validateCalls = 0;

  @override
  final detailsFormKey = GlobalKey<FormState>();
  @override
  final documentFormKey = GlobalKey<FormState>();
  @override
  final addressFormKey = GlobalKey<FormState>();
  @override
  final postalCodeFormKey = GlobalKey<FormState>();
  @override
  final documentController = TextEditingController();
  @override
  final nameController = TextEditingController();
  @override
  final emailController = TextEditingController();
  @override
  final phoneController = TextEditingController();
  @override
  final postalCodeController = TextEditingController();
  @override
  final sellerController = TextEditingController();

  @override
  bool isDocumentSet = false;
  @override
  bool isPostalCodeSet = false;
  @override
  bool hasFoundAddress = false;
  @override
  bool? isPublicAgency;
  @override
  bool? isRuralProducer;
  @override
  PersonType personType = PersonType.legal;
  @override
  String? postalCode;
  @override
  String? addressNumber;
  @override
  String? addressComplement;
  @override
  Address manualAddress = const Address.empty();

  @override
  bool get hasCustomerAddress => false;
  @override
  bool get iDontKnowPostalCode => false;
  @override
  bool get isFestaDoCaminhoneiro => false;
  @override
  String get socialNetworkType => 'Instagram';
  @override
  get company => null;
  @override
  get user => null;
  @override
  List<City> get cities => const [];
  @override
  List<Neighborhood> get neighborhoods => const [];
  @override
  List<StreetAddress> get streetAddresses => const [];
  @override
  List<StreetAddressType> get filteredStreetAddresses => const [];
  @override
  List<FederalUnit> get filteredFederalUnits => const [];
  @override
  String? get initialStreetAddressTypeValue => null;
  @override
  String? get initialStreetAddressValue => null;
  @override
  String? get initialNeighborhoodValue => null;
  @override
  String? get initialCityValue => null;
  @override
  String? get initialFederalUnitValue => null;

  @override
  Future<void> getStreetAddressTypes() async {}
  @override
  Future<void> getFederalUnits() async {}

  @override
  bool validateForms() {
    validateCalls++;
    return detailsFormKey.currentState!.validate();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _FakeCreatorCubit creator;

  setUp(() => creator = _FakeCreatorCubit());

  Future<void> boot(WidgetTester tester,
      {Size size = const Size(780, 1688)}) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 2
      ..padding = const FakeViewPadding(top: 88);
    addTearDown(tester.view.reset);
    // O endereço lê o GoRouter no build: a tela precisa de um em volta.
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, __) => const SignUpPage()),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<SignInCubit>.value(value: _FakeSignInCubit()),
          BlocProvider<MenuCubit>.value(value: _FakeMenuCubit()),
          BlocProvider<CustomerCreatorCubit>.value(value: creator),
        ],
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('criar conta PJ no padrao do login, sem chat', (tester) async {
    await boot(tester);

    expect(find.text('Criar conta PJ'), findsOneWidget);
    expect(find.text('CNPJ'), findsOneWidget);
    expect(find.text('Digite o CNPJ'), findsOneWidget);
    expect(find.text('Razão Social'), findsOneWidget);
    expect(find.text('E-mail'), findsOneWidget);
    expect(find.text('Telefone'), findsOneWidget);
    expect(find.text('Próximo'), findsOneWidget);
    expect(find.byTooltip('Voltar'), findsOneWidget);
    expect(find.byType(ChatButton), findsNothing);
    expect(find.byType(AppBar), findsNothing);
    expect(tester.takeException(), isNull);

    await saveFlowShot(tester, 'sign_up');
  });

  testWidgets('Próximo valida o formulário', (tester) async {
    await boot(tester);

    await tester.ensureVisible(find.text('Próximo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Próximo'));
    await tester.pumpAndSettle();

    expect(creator.validateCalls, 1);
    expect(find.text('Campo obrigatório'), findsWidgets);
  });

  testWidgets('consulta do CNPJ mostra indicador discreto', (tester) async {
    await boot(tester);

    creator.loading();
    await tester.pump();
    await tester.pump();

    final spinners = tester
        .widgetList<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator))
        .toList();
    // Um no sufixo do CNPJ (cinza, pequeno) e um no botão.
    expect(spinners, hasLength(2));
    final noCampo =
        tester.getSize(find.byType(CircularProgressIndicator).first);
    expect(noCampo.width, lessThanOrEqualTo(20));
  });

  testWidgets('voltar abre o diálogo de cancelar', (tester) async {
    getIt.registerSingleton<CustomerCreatorCubit>(creator);
    addTearDown(() => getIt.unregister<CustomerCreatorCubit>());
    await boot(tester);

    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();

    expect(find.text('Deseja cancelar o cadastro?'), findsOneWidget);
    expect(find.text('Não'), findsOneWidget);
    expect(find.text('Sim'), findsOneWidget);
  });

  testWidgets('tela larga renderiza sem erro', (tester) async {
    await boot(tester, size: const Size(2560, 1600));

    expect(find.text('Criar conta PJ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
