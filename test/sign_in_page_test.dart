import 'package:app_jspecas/core/config/marca.dart';
import 'package:app_jspecas/modules/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:app_jspecas/modules/auth/presentation/bloc/sign_in_states.dart';
import 'package:app_jspecas/modules/auth/presentation/pages/sign_in_page.dart';
import 'package:app_jspecas/modules/user/domain/entities/user_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'flow_shot.dart';

/// Só o que a tela de login usa; o resto do SignInCubit não é tocado.
class _FakeSignInCubit extends Cubit<SignInState> implements SignInCubit {
  _FakeSignInCubit() : super(SignInInitial());

  @override
  final usernameController = TextEditingController();
  @override
  final passwordController = TextEditingController();
  @override
  final formKey = GlobalKey<FormState>();

  var userType = UserType.seller;
  var signInCalls = 0;
  var resetCalls = 0;

  @override
  bool get isSeller => userType == UserType.seller;

  @override
  void setUsername(String username) {}

  @override
  void setPassword(String password) {}

  @override
  void showPassword() => emit(SignInLoaded(
        isPasswordVisible: !(state is SignInLoaded &&
            (state as SignInLoaded).isPasswordVisible),
      ));

  @override
  Future<void> saveUserType({required UserType userType}) async {
    this.userType = userType;
    emit(SignInCheckBoxChange(userType: userType));
  }

  @override
  Future<void> signIn() async => signInCalls++;

  @override
  Future<void> requestPasswordReset() async => resetCalls++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _FakeSignInCubit cubit;

  setUp(() => cubit = _FakeSignInCubit());

  Future<void> boot(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2
      // Barra de status do design (44px).
      ..padding = const FakeViewPadding(top: 88);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: BlocProvider<SignInCubit>.value(
          value: cubit,
          child: const SignInPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('tela unica com hero e formulario do design', (tester) async {
    await boot(tester);

    expect(find.text(Marca.ramo), findsOneWidget);
    expect(find.text('Força de Vendas'), findsOneWidget);
    expect(find.text('FORÇA DE VENDAS'), findsOneWidget);
    expect(find.text('Pedidos e carteira\nna palma da mão.'), findsOneWidget);
    expect(find.text('Entrar'), findsNWidgets(2));
    expect(find.text('Usuário'), findsOneWidget);
    expect(find.text('Senha'), findsOneWidget);
    expect(find.text('Sou vendedor(a)'), findsOneWidget);
    expect(find.text('Esqueci a senha'), findsOneWidget);
    expect(find.text('Criar conta PJ'), findsOneWidget);
    expect(find.text(Marca.telefone, skipOffstage: false), findsOneWidget);
    expect(tester.takeException(), isNull);

    await saveFlowShot(tester, 'login');
  });

  testWidgets('desmarcar vendedor troca para CNPJ e de volta', (tester) async {
    await boot(tester);

    await tester.tap(find.text('Sou vendedor(a)'));
    await tester.pumpAndSettle();
    expect(cubit.userType, UserType.b2b);
    expect(find.text('CNPJ'), findsOneWidget);
    expect(find.text('00.000.000/0000-00'), findsOneWidget);

    await tester.tap(find.text('Sou vendedor(a)'));
    await tester.pumpAndSettle();
    expect(cubit.userType, UserType.seller);
    expect(find.text('Usuário'), findsOneWidget);
  });

  testWidgets('valida campos vazios e so chama signIn quando preenchidos',
      (tester) async {
    await boot(tester);

    await tester.ensureVisible(find.widgetWithText(InkWell, 'Entrar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(InkWell, 'Entrar'));
    await tester.pumpAndSettle();
    expect(cubit.signInCalls, 0);

    await tester.enterText(find.byType(TextFormField).at(0), 'vendedor');
    await tester.enterText(find.byType(TextFormField).at(1), 'segredo');
    await tester.ensureVisible(find.widgetWithText(InkWell, 'Entrar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(InkWell, 'Entrar'));
    await tester.pumpAndSettle();
    expect(cubit.signInCalls, 1);
  });

  testWidgets('olho alterna a senha visivel', (tester) async {
    await boot(tester);

    EditableText senha() =>
        tester.widget<EditableText>(find.byType(EditableText).at(1));
    expect(senha().obscureText, isTrue);
    await tester.tap(find.byIcon(Icons.visibility_off_outlined));
    await tester.pumpAndSettle();
    expect(senha().obscureText, isFalse);
  });

  testWidgets('esqueci a senha pede reset por CNPJ quando empresa',
      (tester) async {
    await boot(tester);

    await tester.tap(find.text('Sou vendedor(a)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Esqueci a senha'));
    await tester.pumpAndSettle();
    expect(cubit.resetCalls, 1);
  });
}
