// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:app_jspecas/modules/stock/data/datasources/stock_datasource.dart';
import 'package:app_jspecas/modules/stock/presentation/pages/stock_details_page.dart';
import 'package:app_jspecas/modules/stock/presentation/widgets/product_order_row.dart';

import '../../customers_page_test.dart' show FakeRestClient;

void main() {
  group('StockProduct.fromJson — campo disponivel', () {
    test('marca estoqueInformado=true quando disponivel > 0', () {
      final p = StockProduct.fromJson({
        'codprod': 101,
        'descrprod': 'FILTRO OLEO',
        'unidade': 'PC',
        'disponivel': 12,
        'preco': 35.9,
      });

      expect(p.disponivel, 12);
      expect(p.estoqueInformado, isTrue);
    });

    test('marca estoqueInformado=true quando disponivel == 0', () {
      final p = StockProduct.fromJson({
        'codprod': 102,
        'descrprod': 'FILTRO AR',
        'unidade': 'PC',
        'disponivel': 0,
      });

      expect(p.disponivel, 0);
      expect(p.estoqueInformado, isTrue);
    });

    test('marca estoqueInformado=false quando disponivel ausente, nulo ou invalido',
        () {
      final ausente = StockProduct.fromJson({
        'codprod': 103,
        'descrprod': 'VELA IGNICAO',
      });
      final nulo = StockProduct.fromJson({
        'codprod': 104,
        'descrprod': 'VELA IGNICAO',
        'disponivel': null,
      });
      final invalido = StockProduct.fromJson({
        'codprod': 105,
        'descrprod': 'VELA IGNICAO',
        'disponivel': 'nao-numero',
      });

      for (final p in [ausente, nulo, invalido]) {
        expect(p.disponivel, 0);
        expect(p.estoqueInformado, isFalse);
      }
    });

    test('naUnidade preserva estoqueInformado', () {
      final semCampo = StockProduct.fromJson({
        'codprod': 106,
        'unidade': 'PC',
        'unidades': [
          {'codvol': 'PC', 'fator': 1, 'multiplicador': 1, 'passo': 1, 'padrao': true},
          {'codvol': 'CX', 'fator': 10, 'multiplicador': 1, 'passo': 1, 'padrao': false},
        ],
      });
      final comCampo = StockProduct.fromJson({
        'codprod': 107,
        'unidade': 'PC',
        'disponivel': 25,
        'unidades': [
          {'codvol': 'PC', 'fator': 1, 'multiplicador': 1, 'passo': 1, 'padrao': true},
          {'codvol': 'CX', 'fator': 10, 'multiplicador': 1, 'passo': 1, 'padrao': false},
        ],
      });

      expect(semCampo.naUnidade('CX').estoqueInformado, isFalse);
      expect(comCampo.naUnidade('CX').estoqueInformado, isTrue);
      expect(comCampo.naUnidade('CX').disponivel, 2);
      expect(comCampo.naUnidade('CX').unidade, 'CX');
    });
  });

  group('SimilarProductsStrip / SimilarProductCard — exibicao de estoque', () {
    Widget wrap(
      Widget child, {
      double width = 320,
      double textScale = 1.0,
    }) {
      return MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 640),
            textScaler: TextScaler.linear(textScale),
          ),
          child: Scaffold(
            body: SizedBox(width: width, child: child),
          ),
        ),
      );
    }

    testWidgets(
      'mostra estoque disponivel, sem estoque e omite quando campo ausente, com cards de altura igual e sem overflow em tela estreita',
      (tester) async {
        final comEstoque = StockProduct.fromJson({
          'codprod': 201,
          'descrprod': 'AMORTECEDOR DIANTEIRO PRESSURIZADO LINHA PESADA LONGO',
          'marca': 'COFAP',
          'unidade': 'PC',
          'disponivel': 12,
          'preco': 189.9,
          'preco_original': 220.0,
        });
        final semEstoque = StockProduct.fromJson({
          'codprod': 202,
          'descrprod': 'AMORTECEDOR DIANTEIRO',
          'marca': 'MONROE',
          'unidade': 'PC',
          'disponivel': 0,
          'preco': 199.0,
        });
        final campoAusente = StockProduct.fromJson({
          'codprod': 203,
          'descrprod': 'AMORTECEDOR DIANTEIRO SEM SALDO INFORMADO',
          'marca': 'NAKATA',
          'unidade': 'PC',
          'preco': 175.0,
        });

        await tester.pumpWidget(
          wrap(
            SimilarProductsStrip(
              carregando: false,
              produtos: [comEstoque, semEstoque, campoAusente],
              quantidades: const {},
              onQuantidade: (_, __) {},
            ),
            width: 320,
            textScale: 1.15,
          ),
        );
        await tester.pump();

        expect(tester.takeException(), isNull);

        // Card 1: com estoque -> verde com quantidade e unidade.
        final textoComEstoque = find.text('Estoque 12 PC');
        expect(textoComEstoque, findsOneWidget);
        final widgetComEstoque = tester.widget<Text>(textoComEstoque);
        expect(widgetComEstoque.style?.color, Colors.green.shade800);

        // Card 2: sem estoque -> indicação clara em disabledColor.
        final textoSemEstoque = find.text('Sem estoque');
        expect(textoSemEstoque, findsOneWidget);
        final widgetSemEstoque = tester.widget<Text>(textoSemEstoque);
        final ctx = tester.element(textoSemEstoque);
        expect(widgetSemEstoque.style?.color, Theme.of(ctx).disabledColor);

        // Rola para garantir que o 3º card (campo ausente) está montado.
        await tester.drag(find.byType(ListView), const Offset(-300, 0));
        await tester.pump();
        expect(tester.takeException(), isNull);

        // Card 3 (campo ausente): não adiciona nenhum rótulo de estoque nem "Sem estoque".
        final cardAusente = find.byWidgetPredicate(
          (w) => w is SimilarProductCard && w.produto.codprod == 203,
        );
        expect(cardAusente, findsOneWidget);
        expect(
          find.descendant(
            of: cardAusente,
            matching: find.textContaining('Estoque'),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: cardAusente,
            matching: find.text('Sem estoque'),
          ),
          findsNothing,
        );

        // Todos os cards renderizados têm exatamente a mesma altura.
        final cards = tester.widgetList<SimilarProductCard>(
          find.byType(SimilarProductCard),
        );
        expect(cards.length, greaterThanOrEqualTo(2));
        final alturas = find
            .byType(SimilarProductCard)
            .evaluate()
            .map((e) => (e.renderObject! as RenderBox).size.height)
            .toSet();
        expect(alturas, hasLength(1));
      },
    );

    testWidgets('similar com estoque e sem unidade exibe apenas Estoque N',
        (tester) async {
      final semUnidade = StockProduct.fromJson({
        'codprod': 204,
        'descrprod': 'BUCHA SUSPENSÃO',
        'disponivel': 5,
        'preco': 18.0,
      });

      await tester.pumpWidget(
        wrap(
          SimilarProductsStrip(
            carregando: false,
            produtos: [semUnidade],
            quantidades: const {},
            onQuantidade: (_, __) {},
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Estoque 5'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('StockDetailsPage — similares com estoque e sem chamada extra', () {
    void configurarTelaCelular(WidgetTester tester) {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    testWidgets(
      'usa o campo disponivel da lista de similares sem chamar /products/:id por similar',
      (tester) async {
        configurarTelaCelular(tester);
        final rest = FakeRestClient(
          getResponses: {
            '/products/100': {
              'codprod': 100,
              'descrprod': 'PASTILHA DE FREIO PRINCIPAL',
              'unidade': 'JG',
              'disponivel': 7,
              'preco': 120.0,
              'estoque_por_local': const [],
            },
            '/products/100/similares': {
              'produtos': [
                {
                  'codprod': 101,
                  'descrprod': 'PASTILHA SIMILAR COM SALDO',
                  'marca': 'FRAS-LE',
                  'unidade': 'JG',
                  'disponivel': 9,
                  'preco': 115.0,
                },
                {
                  'codprod': 102,
                  'descrprod': 'PASTILHA SIMILAR ZERADA',
                  'marca': 'COBREQ',
                  'unidade': 'JG',
                  'disponivel': 0,
                  'preco': 110.0,
                },
                {
                  'codprod': 103,
                  'descrprod': 'PASTILHA SIMILAR SEM CAMPO',
                  'marca': 'SYL',
                  'unidade': 'JG',
                  'preco': 105.0,
                },
              ],
            },
          },
        );

        await tester.pumpWidget(
          MaterialApp(
            home: StockDetailsPage(
              codprod: 100,
              descricao: 'PASTILHA',
              datasource: StockDatasource(restClient: rest),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Apenas 1 chamada do produto principal e 1 dos similares — nenhuma por similar.
        expect(rest.calls, hasLength(2));
        expect(rest.calls.first, startsWith('GET /products/100 '));
        expect(rest.calls.last, startsWith('GET /products/100/similares '));

        // Produto principal mantém exibição original inalterada.
        expect(find.text('Disponível'), findsOneWidget);
        expect(find.text('7 JG'), findsOneWidget);

        // Rola até a seção de similares.
        await tester.scrollUntilVisible(
          find.text('Produtos similares'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        expect(find.text('Estoque 9 JG'), findsOneWidget);
        expect(find.text('Sem estoque'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'falha ao carregar similares nao impede a tela de detalhe de abrir',
      (tester) async {
        configurarTelaCelular(tester);
        final rest = FakeRestClient(
          getResponses: {
            // Apenas o produto principal responde; /products/100/similares dá 404.
            '/products/100': {
              'codprod': 100,
              'descrprod': 'DISCO DE FREIO',
              'unidade': 'PC',
              'disponivel': 4,
              'preco': 210.0,
              'estoque_por_local': const [],
            },
          },
        );

        await tester.pumpWidget(
          MaterialApp(
            home: StockDetailsPage(
              codprod: 100,
              descricao: 'DISCO',
              datasource: StockDatasource(restClient: rest),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('DISCO DE FREIO'), findsOneWidget);
        expect(find.text('4 PC'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Produtos similares'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        expect(find.text('Nenhum similar cadastrado.'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
