import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Reto 1: saldo acumulado al final de un día.
class BalancePoint extends Equatable {
  const BalancePoint({required this.day, required this.balance});

  final DateTime day;
  final double balance;

  @override
  List<Object?> get props => [day, balance];
}

/// Reto 2: egresos del mes actual frente al mes anterior.
class ExpenseComparison extends Equatable {
  const ExpenseComparison({required this.current, required this.previous});

  final double current;
  final double previous;

  /// Es null si no hubo egresos el mes anterior (evita dividir por cero).
  double? get variation =>
      previous == 0 ? null : (current - previous) / previous * 100;

  @override
  List<Object?> get props => [current, previous];
}

abstract final class DashboardExtras {
  static List<BalancePoint> cumulativeBalance(
    List<Movement> movements, {
    MovementType? type,
    DateTime? from,
    DateTime? to,
  }) {
    final daily = <DateTime, double>{};
    for (final movement in movements) {
      if (type != null && movement.type != type) continue;
      if (from != null && movement.date.isBefore(from)) continue;
      if (to != null && movement.date.isAfter(to)) continue;

      final day = DateTime(
        movement.date.year,
        movement.date.month,
        movement.date.day,
      );
      final signed = movement.isIncome ? movement.amount : -movement.amount;
      daily.update(day, (value) => value + signed, ifAbsent: () => signed);
    }

    final days = daily.keys.toList()..sort();
    var balance = 0.0;
    return [
      for (final day in days)
        BalancePoint(day: day, balance: balance += daily[day]!),
    ];
  }

  static ExpenseComparison compareExpenses(
    List<Movement> movements,
    DateTime reference,
  ) {
    double expensesOf(DateTime month) {
      var total = 0.0;
      for (final movement in movements) {
        if (!movement.isIncome &&
            movement.date.year == month.year &&
            movement.date.month == month.month) {
          total += movement.amount;
        }
      }
      return total;
    }

    return ExpenseComparison(
      current: expensesOf(DateTime(reference.year, reference.month)),
      previous: expensesOf(DateTime(reference.year, reference.month - 1)),
    );
  }

  /// Reto 3: solo exporta categoría y total.
  static String toCsv(List<CategoryTotal> totals) {
    String escape(String value) {
      // Evita que una hoja de cálculo ejecute el texto como fórmula.
      final safe = value.startsWith(RegExp(r'[=+\-@]')) ? "'$value" : value;
      if (!safe.contains(RegExp(r'[",\r\n]'))) return safe;
      return '"${safe.replaceAll('"', '""')}"';
    }

    return [
      'categoria,total',
      for (final item in totals)
        '${escape(item.category)},${item.total.toStringAsFixed(2)}',
    ].join('\n');
  }
}
