import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

class WidgetTestFailingRepository implements WalletRepository {
  bool failOnLoad = false;
  bool failOnAdd = false;

  @override
  Future<WalletSummary> loadSummary() async {
    if (failOnLoad) throw Exception('Error de carga');
    return WalletSummary(movements: [
      Movement(
        id: 't-1',
        title: 'Beca mensual',
        category: 'Estudios',
        amount: 500,
        type: MovementType.income,
        date: DateTime(2026, 11, 1),
      ),
      Movement(
        id: 't-2',
        title: 'Libro software',
        category: 'Material',
        amount: 80,
        type: MovementType.expense,
        date: DateTime(2026, 11, 2),
      ),
    ]);
  }

  @override
  Future<WalletSummary> addMovement(Movement movement) async {
    if (failOnAdd) throw Exception('Error al agregar');
    return WalletSummary(movements: [movement]);
  }

  @override
  Future<WalletSummary> removeMovement(String id) async =>
      const WalletSummary(movements: []);

  @override
  Future<WalletSummary> clearMovements() async =>
      const WalletSummary(movements: []);

  @override
  Future<WalletSummary> updateMovement(Movement movement) async =>
      const WalletSummary(movements: []);

  @override
  Stream<WalletSummary> watchSummary() => Stream.fromFuture(loadSummary());

  @override
  Stream<WalletSummary> watchMonth(DateTime month) => Stream.fromFuture(loadSummary());
}

void main() {
  group('Movements Widgets (Sesión 02 y Retos)', () {
    testWidgets('renderiza la lista de movimientos y el saldo reactivo desde BLoC', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final repo = InMemoryWalletRepository(latency: Duration.zero);
      await tester.pumpWidget(WalletApp(
        firebaseStatus: const FirebaseStatus.notConfigured(),
        repository: repo,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Wallet UNSAAC'), findsOneWidget);
      expect(find.text('Historial de movimientos'), findsOneWidget);
      expect(find.text('Sueldo de prácticas'), findsOneWidget);
      expect(find.text('S/ 1,274.60'), findsOneWidget);
    });

    testWidgets('Reto 4: SegmentedButton filtra movimientos por tipo (Ingresos / Egresos)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final repo = WidgetTestFailingRepository();
      await tester.pumpWidget(WalletApp(
        firebaseStatus: const FirebaseStatus.notConfigured(),
        repository: repo,
      ));
      await tester.pumpAndSettle();

      // Ambos están visibles en 'Todos'
      expect(find.text('Beca mensual'), findsOneWidget);
      expect(find.text('Libro software'), findsOneWidget);

      // Tocar filtro 'Ingresos' dentro del SegmentedButton para evitar ambigüedad con BalanceCard
      await tester.tap(find.descendant(
        of: find.byType(SegmentedButton<MovementFilter>),
        matching: find.text('Ingresos'),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Beca mensual'), findsOneWidget);
      expect(find.text('Libro software'), findsNothing);

      // Tocar filtro 'Egresos'
      await tester.tap(find.descendant(
        of: find.byType(SegmentedButton<MovementFilter>),
        matching: find.text('Egresos'),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Beca mensual'), findsNothing);
      expect(find.text('Libro software'), findsOneWidget);

      // Volver a 'Todos'
      await tester.tap(find.descendant(
        of: find.byType(SegmentedButton<MovementFilter>),
        matching: find.text('Todos'),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Beca mensual'), findsOneWidget);
      expect(find.text('Libro software'), findsOneWidget);
    });

    testWidgets('Reto 3: Muestra SnackBar con botón Reintentar ante un fallo de carga inicial', (
      tester,
    ) async {
      final repo = WidgetTestFailingRepository()..failOnLoad = true;
      await tester.pumpWidget(WalletApp(
        firebaseStatus: const FirebaseStatus.notConfigured(),
        repository: repo,
      ));
      await tester.pumpAndSettle();

      // Debe aparecer la vista de error con botón de reintentar
      expect(find.text('Reintentar'), findsWidgets);
    });
  });
}
