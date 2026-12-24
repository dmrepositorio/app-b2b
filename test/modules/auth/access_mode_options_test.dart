import 'package:flutter_test/flutter_test.dart';
import 'package:app_jspecas/modules/auth/domain/access_mode_options.dart';

void main() {
  test('supervisor, gestor e admin escolhem o modo; vendedor não', () {
    for (final perfil in ['supervisor', 'gestor', 'admin']) {
      expect(accessOptionsForRole(perfil).length, 2, reason: perfil);
    }
    expect(accessOptionsForRole('vendedor').length, 1);
    expect(accessOptionsForRole(null).length, 1);
  });
}
