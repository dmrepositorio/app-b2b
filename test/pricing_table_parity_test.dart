// TEMPORARIO — parity do contrato /tables/price/{id}. Pode apagar.
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_jspecas/modules/princing_table/data/models/pricing_table_model.dart';

void main() {
  group('PricingTableModel x resposta real da API', () {
    test('parseia a tabela 0 (a que o login pede)', () {
      // Copiado da resposta real de GET /api/tables/price/0.
      final json = jsonDecode(
        '{"codtab":0,"nutab":"2453","dtvigor":"17112025 00:00:00","percentual":null}',
      ) as Map<String, dynamic>;

      final model = PricingTableModel.fromJson(json: json);

      expect(model.id, 0);
      expect(model.number, '2453');
      expect(model.effectiveDate, '17112025 00:00:00');
      expect(model.percentage, isNull);
    });

    test('parseia tabela com percentual negativo', () {
      final json = jsonDecode(
        '{"codtab":8,"nutab":"527","dtvigor":"03012019 00:00:00","percentual":-0.5}',
      ) as Map<String, dynamic>;

      final model = PricingTableModel.fromJson(json: json);

      expect(model.id, 8);
      expect(model.number, '527');
      expect(model.percentage, -0.5);
    });

    test('nutab numerico quebraria o app — por isso a API manda string', () {
      final json = jsonDecode(
        '{"codtab":0,"nutab":2453,"dtvigor":null,"percentual":null}',
      ) as Map<String, dynamic>;

      expect(() => PricingTableModel.fromJson(json: json), throwsA(isA<TypeError>()));
    });
  });
}
