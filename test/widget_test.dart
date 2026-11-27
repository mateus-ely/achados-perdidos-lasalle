import 'package:flutter_test/flutter_test.dart';

import 'package:achados_perdidos/util/validacao.dart';

// O app agora depende do Firebase, então aqui testamos só a validação de e-mail.
void main() {
  test('aceita só e-mail institucional', () {
    expect(emailInstitucional('mateus@$dominioInstitucional'), isTrue);
    expect(emailInstitucional('mateus@gmail.com'), isFalse);
    expect(emailInstitucional('mateus'), isFalse);
  });
}
