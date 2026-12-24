import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_extras.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

Movement _movement(double amount, MovementType type, DateTime date) {
  return Movement(
    id: '$amount-$date',
    title: 'Movimiento',
    category: 'General',
    amount: amount,
    type: type,
    date: date,
  );
}

void main() {
  final movements = [
    _movement(500, MovementType.expense, DateTime(2026, 12, 1)),
    _movement(1000, MovementType.income, DateTime(2026, 11, 2)),
    _movement(200, MovementType.expense, DateTime(2026, 11, 4)),
    _movement(50, MovementType.expense, DateTime(2026, 11, 4)),
  ];

  test('acumula el saldo por día en orden cronológico', () {
    final points = DashboardExtras.cumulativeBalance(movements);

    expect(points.map((point) => point.balance), [1000, 750, 250]);
    expect(points.first.day, DateTime(2026, 11, 2));
  });

  test('sin movimientos la serie queda vacía', () {
    expect(DashboardExtras.cumulativeBalance([]), isEmpty);
  });

  test('calcula la variación de egresos', () {
    final result = DashboardExtras.compareExpenses(
      movements,
      DateTime(2026, 12, 15),
    );

    expect(result.variation, 100);
  });

  test('sin egresos anteriores no divide por cero', () {
    final result = DashboardExtras.compareExpenses(
      movements,
      DateTime(2026, 11, 15),
    );

    expect(result.variation, isNull);
  });

  test('en enero compara con diciembre del año anterior', () {
    final result = DashboardExtras.compareExpenses(
      movements,
      DateTime(2027, 1, 10),
    );

    expect(result.previous, 500);
    expect(result.variation, -100);
  });

  test('genera el CSV y protege textos especiales', () {
    final csv = DashboardExtras.toCsv(const [
      CategoryTotal(category: 'Educación', total: 300, count: 2),
      CategoryTotal(category: 'Comida, bebidas', total: 20.5, count: 1),
      CategoryTotal(category: '=SUMA(A1)', total: 1, count: 1),
    ]);

    expect(
      csv,
      'categoria,total\n'
      'Educación,300.00\n'
      '"Comida, bebidas",20.50\n'
      "'=SUMA(A1),1.00",
    );
  });
}
