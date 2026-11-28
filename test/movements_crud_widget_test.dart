import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/movement_tile.dart';

class MockCrudWalletRepository implements WalletRepository {
  MockCrudWalletRepository({List<Movement>? initial}) {
    _items = initial != null ? List.from(initial) : [];
    _controller = StreamController<WalletSummary>.broadcast();
  }

  late final List<Movement> _items;
  late final StreamController<WalletSummary> _controller;
  bool shouldFailUpdate = false;

  void emitCurrent() {
    _controller.add(WalletSummary(movements: List.unmodifiable(_items)));
  }

  @override
  Future<WalletSummary> loadSummary() async {
    return WalletSummary(movements: List.unmodifiable(_items));
  }

  @override
  Stream<WalletSummary> watchSummary() {
    return _controller.stream;
  }

  @override
  Stream<WalletSummary> watchMonth(DateTime month) {
    return _controller.stream;
  }

  @override
  Future<WalletSummary> addMovement(Movement movement) async {
    _items.removeWhere((m) => m.id == movement.id);
    _items.insert(0, movement);
    final summary = WalletSummary(movements: List.unmodifiable(_items));
    _controller.add(summary);
    return summary;
  }

  @override
  Future<WalletSummary> removeMovement(String id) async {
    _items.removeWhere((m) => m.id == id);
    final summary = WalletSummary(movements: List.unmodifiable(_items));
    _controller.add(summary);
    return summary;
  }

  @override
  Future<WalletSummary> updateMovement(Movement movement) async {
    if (shouldFailUpdate) {
      throw Exception('Fallo simulado al actualizar en Firestore');
    }
    final index = _items.indexWhere((m) => m.id == movement.id);
    if (index >= 0) {
      _items[index] = movement;
    }
    final summary = WalletSummary(movements: List.unmodifiable(_items));
    _controller.add(summary);
    return summary;
  }

  @override
  Future<WalletSummary> clearMovements() async {
    _items.clear();
    final summary = const WalletSummary(movements: []);
    _controller.add(summary);
    return summary;
  }

  void dispose() {
    _controller.close();
  }
}

void main() {
  group('Guía 06 - CRUD reactivo, BLoC y Retos de Entregable D3', () {
    late Movement mov1;
    late Movement mov2;
    late Movement mov3;

    setUp(() {
      mov1 = Movement(
        id: 'tx-1',
        title: 'Beca Concytec',
        category: 'Investigación',
        amount: 1500.0,
        type: MovementType.income,
        date: DateTime(2026, 11, 10),
      );
      mov2 = Movement(
        id: 'tx-2',
        title: 'Almuerzo Comedor UNSAAC',
        category: 'Alimentación',
        amount: 12.50,
        type: MovementType.expense,
        date: DateTime(2026, 11, 11),
      );
      mov3 = Movement(
        id: 'tx-3',
        title: 'Materiales Tesis',
        category: 'Investigación',
        amount: 85.0,
        type: MovementType.expense,
        date: DateTime(2026, 11, 12),
      );
    });

    test('MovementsBloc se suscribe reactivamente a watchSummary() con emit.forEach', () async {
      final repo = MockCrudWalletRepository(initial: [mov1]);
      final bloc = MovementsBloc(repository: repo);

      final states = <MovementsState>[];
      final subscription = bloc.stream.listen(states.add);

      bloc.add(const MovementsStarted());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      repo.emitCurrent();
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(states.any((s) => s is MovementsLoading), isTrue);
      expect(states.any((s) => s is MovementsReady && s.summary.movements.length == 1), isTrue);

      // Emisión reactiva desde repositorio
      repo.addMovement(mov2);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final latestState = states.last;
      expect(latestState, isA<MovementsReady>());
      expect((latestState as MovementsReady).summary.movements.length, 2);

      await subscription.cancel();
      await bloc.close();
      repo.dispose();
    });

    test('Reto 1: Actualización optimista y rollback automático ante error', () async {
      final repo = MockCrudWalletRepository(initial: [mov1]);
      repo.shouldFailUpdate = true;
      final bloc = MovementsBloc(repository: repo);

      final states = <MovementsState>[];
      final subscription = bloc.stream.listen(states.add);

      bloc.add(const MovementsStarted());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      repo.emitCurrent();
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final updatedMov = mov1.copyWith(title: 'Beca Modificada', amount: 2000.0);
      bloc.add(MovementUpdated(updatedMov));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      // Debe haber emitido el estado optimista con isSaving: true
      final optimisticState = states.firstWhere(
        (s) => s is MovementsReady && s.summary.movements.first.title == 'Beca Modificada',
      ) as MovementsReady;
      expect(optimisticState.isSaving, isTrue);

      // Y luego emitir MovementsFailure con rollback al título original
      final failureState = states.last as MovementsFailure;
      expect(failureState.message, MovementsBloc.updateErrorMessage);
      expect(failureState.lastReadyState?.summary.movements.first.title, 'Beca Concytec');

      await subscription.cancel();
      await bloc.close();
      repo.dispose();
    });

    test('Reto 2: Filtro y búsqueda interactiva por texto en MovementsReady', () async {
      final ready = MovementsReady(
        summary: WalletSummary(movements: [mov1, mov2, mov3]),
        searchQuery: 'Comedor',
      );

      expect(ready.visibleMovements.length, 1);
      expect(ready.visibleMovements.first.title, 'Almuerzo Comedor UNSAAC');

      final categoryFilter = MovementsReady(
        summary: WalletSummary(movements: [mov1, mov2, mov3]),
        searchQuery: 'Investigación',
      );
      expect(categoryFilter.visibleMovements.length, 2);
    });

    testWidgets('Reto 2 en UI: Búsqueda interactiva filtra ListView.builder en tiempo real', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final repo = InMemoryWalletRepository(latency: Duration.zero, movements: [mov1, mov2, mov3]);

      await tester.pumpWidget(
        WalletApp(
          firebaseStatus: const FirebaseStatus.notConfigured(),
          repository: repo,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Beca Concytec'), findsOneWidget);
      expect(find.text('Almuerzo Comedor UNSAAC'), findsOneWidget);
      expect(find.text('Materiales Tesis'), findsOneWidget);

      // Escribir en la barra de búsqueda
      final searchField = find.byType(TextField);
      expect(searchField, findsOneWidget);
      await tester.enterText(searchField, 'Comedor');
      await tester.pumpAndSettle();

      expect(find.text('Almuerzo Comedor UNSAAC'), findsOneWidget);
      expect(find.text('Beca Concytec'), findsNothing);
      expect(find.text('Materiales Tesis'), findsNothing);

      // Limpiar búsqueda
      final clearBtn = find.byIcon(Icons.clear_rounded);
      expect(clearBtn, findsOneWidget);
      await tester.tap(clearBtn);
      await tester.pumpAndSettle();

      expect(find.text('Beca Concytec'), findsOneWidget);
      expect(find.text('Almuerzo Comedor UNSAAC'), findsOneWidget);
    });

    testWidgets('Reto 2 en UI: Búsqueda sin resultados muestra estado vacío descriptivo', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final repo = InMemoryWalletRepository(latency: Duration.zero, movements: [mov1]);

      await tester.pumpWidget(
        WalletApp(
          firebaseStatus: const FirebaseStatus.notConfigured(),
          repository: repo,
        ),
      );
      await tester.pumpAndSettle();

      final searchField = find.byType(TextField);
      await tester.enterText(searchField, 'Inexistente XYZ');
      await tester.pumpAndSettle();

      expect(find.text('No se encontraron movimientos para "Inexistente XYZ".'), findsOneWidget);
      expect(find.byIcon(Icons.search_off_rounded), findsOneWidget);
    });

    testWidgets('Reto 3 en UI: Eliminación con confirmación y SnackBar de restauración (Deshacer)', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final repo = InMemoryWalletRepository(latency: Duration.zero, movements: [mov1]);

      await tester.pumpWidget(
        WalletApp(
          firebaseStatus: const FirebaseStatus.notConfigured(),
          repository: repo,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Beca Concytec'), findsOneWidget);

      // Tocar botón eliminar
      final deleteBtn = find.byIcon(Icons.delete_outline_rounded);
      await tester.tap(deleteBtn);
      await tester.pumpAndSettle();

      // Diálogo de confirmación
      expect(find.text('¿Eliminar movimiento?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
      await tester.pumpAndSettle();

      // Lista vacía y SnackBar visible con botón Deshacer
      expect(find.text('Beca Concytec'), findsNothing);
      expect(find.text('Movimiento "Beca Concytec" eliminado'), findsOneWidget);
      expect(find.text('Deshacer'), findsOneWidget);

      // Tocar Deshacer
      await tester.tap(find.text('Deshacer'));
      await tester.pumpAndSettle();

      // Movimiento restaurado
      expect(find.text('Beca Concytec'), findsOneWidget);
    });

    testWidgets('Paso 11: ListView.builder renderiza ítems con ValueKey', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final repo = InMemoryWalletRepository(latency: Duration.zero, movements: [mov1, mov2]);

      await tester.pumpWidget(
        WalletApp(
          firebaseStatus: const FirebaseStatus.notConfigured(),
          repository: repo,
        ),
      );
      await tester.pumpAndSettle();

      final tile1Finder = find.byKey(ValueKey(mov1.id));
      final tile2Finder = find.byKey(ValueKey(mov2.id));

      expect(tile1Finder, findsOneWidget);
      expect(tile2Finder, findsOneWidget);
      expect(find.byType(MovementTile), findsNWidgets(2));
    });
  });
}
