import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

/// Total agregado por categoría para el gráfico circular.
class CategoryTotal extends Equatable {
  const CategoryTotal({
    required this.category,
    required this.total,
    required this.count,
  });

  final String category;
  final double total;
  final int count;

  @override
  List<Object?> get props => [category, total, count];
}

/// Ingresos y egresos de un mes para el gráfico de barras.
class MonthlyTotal extends Equatable {
  const MonthlyTotal({
    required this.year,
    required this.month,
    required this.income,
    required this.expenses,
  });

  final int year;
  final int month;
  final double income;
  final double expenses;

  String get label {
    const names = [
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'set',
      'oct',
      'nov',
      'dic',
    ];
    return '${names[month - 1]} ${year.toString().substring(2)}';
  }

  @override
  List<Object?> get props => [year, month, income, expenses];
}

/// Resultado del panel: indicadores y series agregadas.
class DashboardData extends Equatable {
  const DashboardData({
    required this.income,
    required this.expenses,
    required this.balance,
    required this.byCategory,
    required this.byMonth,
    required this.movementCount,
  });

  final double income;
  final double expenses;
  final double balance;
  final List<CategoryTotal> byCategory;
  final List<MonthlyTotal> byMonth;
  final int movementCount;

  bool get isEmpty => movementCount == 0;

  @override
  List<Object?> get props => [
    income,
    expenses,
    balance,
    byCategory,
    byMonth,
    movementCount,
  ];
}

/// Filtros del panel: tipo de movimiento y rango de fechas.
class DashboardFilter extends Equatable {
  const DashboardFilter({this.type, this.from, this.to});

  final MovementType? type;
  final DateTime? from;
  final DateTime? to;

  DashboardFilter copyWith({
    MovementType? type,
    DateTime? from,
    DateTime? to,
    bool clearType = false,
    bool clearRange = false,
  }) {
    return DashboardFilter(
      type: clearType ? null : (type ?? this.type),
      from: clearRange ? null : (from ?? this.from),
      to: clearRange ? null : (to ?? this.to),
    );
  }

  @override
  List<Object?> get props => [type, from, to];
}

/// Calcula el panel en el dominio, sin widgets ni Firestore.
abstract final class DashboardCalculator {
  static DashboardData build(
    WalletSummary summary, {
    MovementType? type,
    DateTime? from,
    DateTime? to,
  }) {
    final filtered = summary.movements.where((movement) {
      if (type != null && movement.type != type) return false;
      if (from != null && movement.date.isBefore(from)) return false;
      if (to != null && movement.date.isAfter(to)) return false;
      return true;
    }).toList();

    var income = 0.0;
    var expenses = 0.0;
    final categoryMap = <String, double>{};
    final categoryCount = <String, int>{};
    final monthIncome = <String, double>{};
    final monthExpenses = <String, double>{};
    final monthKeys = <String, (int, int)>{};

    for (final movement in filtered) {
      if (movement.isIncome) {
        income += movement.amount;
      } else {
        expenses += movement.amount;
      }
      categoryMap.update(
        movement.category,
        (value) => value + movement.amount,
        ifAbsent: () => movement.amount,
      );
      categoryCount.update(
        movement.category,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
      final key = '${movement.date.year}-${movement.date.month}';
      monthKeys[key] = (movement.date.year, movement.date.month);
      if (movement.isIncome) {
        monthIncome.update(
          key,
          (value) => value + movement.amount,
          ifAbsent: () => movement.amount,
        );
      } else {
        monthExpenses.update(
          key,
          (value) => value + movement.amount,
          ifAbsent: () => movement.amount,
        );
      }
    }

    final byCategory =
        categoryMap.entries
            .map(
              (entry) => CategoryTotal(
                category: entry.key,
                total: entry.value,
                count: categoryCount[entry.key] ?? 0,
              ),
            )
            .toList()
          ..sort((a, b) => b.total.compareTo(a.total));

    final byMonth =
        monthKeys.entries
            .map(
              (entry) => MonthlyTotal(
                year: entry.value.$1,
                month: entry.value.$2,
                income: monthIncome[entry.key] ?? 0,
                expenses: monthExpenses[entry.key] ?? 0,
              ),
            )
            .toList()
          ..sort((a, b) {
            final yearCompare = a.year.compareTo(b.year);
            return yearCompare != 0 ? yearCompare : a.month.compareTo(b.month);
          });

    return DashboardData(
      income: income,
      expenses: expenses,
      balance: income - expenses,
      byCategory: byCategory,
      byMonth: byMonth,
      movementCount: filtered.length,
    );
  }
}
