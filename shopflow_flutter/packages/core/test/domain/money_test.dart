import 'package:flutter_test/flutter_test.dart';
import 'package:shopflow_core/shopflow_core.dart';

void main() {
  group('Money', () {
    test('converte decimal para centavos sem erro de ponto flutuante', () {
      expect(Money.fromDecimal(19.99).cents, 1999);
      expect(
        Money.fromDecimal(0.1) + Money.fromDecimal(0.2),
        Money.fromCents(30),
      );
    });

    test('multiplica pela quantidade', () {
      expect(Money.fromCents(1250) * 3, Money.fromCents(3750));
    });

    test('formata no padrão brasileiro', () {
      expect(Money.fromCents(5).format(), r'R$ 0,05');
      expect(Money.fromCents(123456789).format(), r'R$ 1.234.567,89');
    });

    test('rejeita valores negativos', () {
      expect(() => Money.fromCents(-1), throwsArgumentError);
    });

    test('rejeita operações entre moedas diferentes', () {
      final usd = Money.fromCents(100, currency: 'USD');
      expect(() => Money.fromCents(100) + usd, throwsArgumentError);
    });
  });
}
