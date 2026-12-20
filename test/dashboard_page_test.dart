import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';

class _FailingOnceWalletRepository extends InMemoryWalletRepository {
  _FailingOnceWalletRepository({super.movements}) : super(latency: Duration.zero);
  bool _failedOnce = false;

  @override
  Stream<WalletSummary> watchSummary() async* {
    if (!_failedOnce) {
      _failedOnce = true;
      throw Exception('Error temporal de lectura');
    }
    yield* super.watchSummary();
  }
}

void main() {
  final testMovements = [
    Movement(
      id: 'd1',
      title: 'Sueldo',
      category: 'Trabajo',
      amount: 1200,
      type: MovementType.income,
      date: DateTime(2026, 7, 5),
    ),
    Movement(
      id: 'd2',
      title: 'Comida julio',
      category: 'Alimentación',
      amount: 200,
      type: MovementType.expense,
      date: DateTime(2026, 7, 15),
    ),
    Movement(
      id: 'd3',
      title: 'Beca',
      category: 'Beca',
      amount: 500,
      type: MovementType.income,
      date: DateTime(2026, 8, 2),
    ),
    Movement(
      id: 'd4',
      title: 'Comida agosto',
      category: 'Alimentación',
      amount: 300,
      type: MovementType.expense,
      date: DateTime(2026, 8, 12),
    ),
  ];

  Widget buildSubject(MovementsBloc bloc) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: BlocProvider<MovementsBloc>.value(
        value: bloc,
        child: DashboardPage(referenceDate: DateTime(2026, 8, 20)),
      ),
    );
  }

  group('DashboardPage widget tests (Sesión 08 - Cierre D4)', () {
    testWidgets('muestra KPIs, variación mensual y las 3 gráficas fl_chart', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(430, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final repo = InMemoryWalletRepository(
        latency: Duration.zero,
        movements: testMovements,
      );
      final bloc = MovementsBloc(repository: repo)
        ..add(const MovementsStarted());
      addTearDown(() {
        bloc.close();
      });

      await tester.pumpWidget(buildSubject(bloc));
      await tester.pumpAndSettle();

      expect(find.text('Panel Financiero'), findsOneWidget);
      expect(find.text('S/ 1,200.00'), findsWidgets);
      expect(find.text('S/ 1,700.00'), findsOneWidget);
      expect(find.text('S/ 500.00'), findsWidgets);
      expect(find.text('+50.0%'), findsOneWidget);

      expect(find.byType(PieChart), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(find.byType(BarChart), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(find.byType(LineChart), findsOneWidget);
    });

    testWidgets('filtrar por Egresos actualiza los KPIs y oculta ingresos', (
      tester,
    ) async {
      final repo = InMemoryWalletRepository(
        latency: Duration.zero,
        movements: testMovements,
      );
      final bloc = MovementsBloc(repository: repo)
        ..add(const MovementsStarted());
      addTearDown(() {
        bloc.close();
      });

      await tester.pumpWidget(buildSubject(bloc));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Egresos').first);
      await tester.pumpAndSettle();

      // Solo 2 egresos -> ingresos en S/ 0.00 y egresos en S/ 500.00
      expect(find.text('S/ 0.00'), findsOneWidget);
      expect(find.text('-S/ 500.00'), findsOneWidget);
    });

    testWidgets('muestra estado vacío limpio cuando no hay movimientos', (
      tester,
    ) async {
      final repo = InMemoryWalletRepository(
        latency: Duration.zero,
        movements: const [],
      );
      final bloc = MovementsBloc(repository: repo)
        ..add(const MovementsStarted());
      addTearDown(() {
        bloc.close();
      });

      await tester.pumpWidget(buildSubject(bloc));
      await tester.pumpAndSettle();

      expect(find.text('Sin datos para mostrar'), findsOneWidget);
      expect(find.byType(PieChart), findsNothing);
    });

    testWidgets('muestra vista de error con botón Reintentar ante fallo del repositorio', (
      tester,
    ) async {
      final repo = _FailingOnceWalletRepository(
        movements: testMovements,
      );
      final bloc = MovementsBloc(repository: repo)
        ..add(const MovementsStarted());
      addTearDown(() {
        bloc.close();
      });

      await tester.pumpWidget(buildSubject(bloc));
      await tester.pumpAndSettle();

      expect(find.text('Reintentar'), findsOneWidget);

      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(find.text('Resumen analítico'), findsOneWidget);
    });

    testWidgets('Reto 3: botón Exportar CSV copia totales agregados y muestra SnackBar', (
      tester,
    ) async {
      String? copiedText;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copiedText = (call.arguments as Map)['text'] as String?;
        }
        return null;
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      final repo = InMemoryWalletRepository(
        latency: Duration.zero,
        movements: testMovements,
      );
      final bloc = MovementsBloc(repository: repo)
        ..add(const MovementsStarted());
      addTearDown(() {
        bloc.close();
      });

      await tester.pumpWidget(buildSubject(bloc));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Exportar CSV agregado'));
      await tester.pumpAndSettle();

      expect(copiedText, isNotNull);
      expect(copiedText, startsWith('categoria,monto_soles,porcentaje'));
      expect(copiedText, contains('Trabajo,1200.00'));
      expect(
        find.text('Resumen CSV copiado al portapapeles (solo totales agregados).'),
        findsOneWidget,
      );
    });
  });
}
