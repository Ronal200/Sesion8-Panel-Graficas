import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';

Future<void> _pumpDashboard(WidgetTester tester) async {
  final repository = InMemoryWalletRepository(latency: Duration.zero);
  await tester.pumpWidget(
    MaterialApp(
      home: BlocProvider<MovementsBloc>(
        create: (_) =>
            MovementsBloc(repository: repository)
              ..add(const MovementsStarted()),
        child: const DashboardPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('el panel muestra indicadores y las dos gráficas', (
    tester,
  ) async {
    await _pumpDashboard(tester);

    expect(find.text('Panel'), findsOneWidget);
    expect(find.text('Distribución por categoría'), findsOneWidget);
    expect(find.text('Ingresos y egresos por mes'), findsOneWidget);
    expect(find.text('Ingresos'), findsWidgets);
    expect(find.text('Egresos'), findsWidgets);
    expect(
      find.text('7 movimientos en el período seleccionado'),
      findsOneWidget,
    );
  });

  testWidgets('los filtros de tipo actualizan el panel', (tester) async {
    await _pumpDashboard(tester);

    await tester.tap(find.byKey(const Key('dashboard_filter_expense')));
    await tester.pumpAndSettle();

    expect(
      find.text('4 movimientos en el período seleccionado'),
      findsOneWidget,
    );
  });
}
