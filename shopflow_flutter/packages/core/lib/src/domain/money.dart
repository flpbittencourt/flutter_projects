import 'package:equatable/equatable.dart';

/// Value Object monetário (shared kernel entre os bounded contexts).
///
/// Armazena o valor em centavos ([int]) para evitar erros de ponto flutuante
/// em somas e multiplicações. É imutável: as operações retornam novas instâncias.
final class Money extends Equatable implements Comparable<Money> {
  const Money._(this.cents, this.currency);

  factory Money.fromCents(int cents, {String currency = defaultCurrency}) {
    if (cents < 0) {
      throw ArgumentError.value(cents, 'cents', 'não pode ser negativo');
    }
    return Money._(cents, currency);
  }

  factory Money.fromDecimal(num value, {String currency = defaultCurrency}) =>
      Money.fromCents((value * 100).round(), currency: currency);

  static const defaultCurrency = 'BRL';
  static const zero = Money._(0, defaultCurrency);

  final int cents;
  final String currency;

  double get amount => cents / 100;

  Money operator +(Money other) {
    _assertSameCurrency(other);
    return Money._(cents + other.cents, currency);
  }

  Money operator *(int quantity) =>
      Money.fromCents(cents * quantity, currency: currency);

  /// Formata no padrão brasileiro: `R$ 1.234,56`.
  String format() {
    final symbol = currency == defaultCurrency ? r'R$' : currency;
    final units = (cents ~/ 100).toString();
    final decimals = (cents % 100).toString().padLeft(2, '0');
    final grouped = StringBuffer();
    for (var i = 0; i < units.length; i++) {
      if (i > 0 && (units.length - i) % 3 == 0) grouped.write('.');
      grouped.write(units[i]);
    }
    return '$symbol $grouped,$decimals';
  }

  @override
  int compareTo(Money other) {
    _assertSameCurrency(other);
    return cents.compareTo(other.cents);
  }

  void _assertSameCurrency(Money other) {
    if (other.currency != currency) {
      throw ArgumentError('Moedas diferentes: $currency e ${other.currency}');
    }
  }

  @override
  List<Object?> get props => [cents, currency];

  @override
  String toString() => format();
}
