import 'dart:async';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';

/// Implementación en memoria del repositorio de la billetera con soporte reactivo.
///
/// Gestiona una copia mutable local inicializada con datos semilla, simula latencia
/// de red y expone streams reactivos mediante [StreamController.broadcast].
class InMemoryWalletRepository implements WalletRepository {
  InMemoryWalletRepository({
    this.latency = const Duration(milliseconds: 350),
    List<Movement>? movements,
  })  : _movements = List<Movement>.of(movements ?? _demoMovements),
        _controller = StreamController<WalletSummary>.broadcast();

  final Duration latency;
  final List<Movement> _movements;
  final StreamController<WalletSummary> _controller;

  Future<void> _simulateNetwork() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
  }

  WalletSummary _snapshot() {
    final activeMovements = _movements.where((m) => !m.isDeleted).toList();
    return WalletSummary(movements: List<Movement>.unmodifiable(activeMovements));
  }

  void _notifyListeners() {
    if (!_controller.isClosed) {
      _controller.add(_snapshot());
    }
  }

  @override
  Stream<WalletSummary> watchSummary() async* {
    yield _snapshot();
    yield* _controller.stream;
  }

  @override
  Stream<WalletSummary> watchMonth(DateTime month) async* {
    WalletSummary filterMonth(WalletSummary summary) {
      final filtered = summary.movements.where((m) =>
          m.date.year == month.year && m.date.month == month.month && !m.isDeleted).toList();
      return WalletSummary(movements: filtered);
    }

    yield filterMonth(_snapshot());
    yield* _controller.stream.map(filterMonth);
  }

  @override
  Future<WalletSummary> loadSummary() async {
    await _simulateNetwork();
    return _snapshot();
  }

  @override
  Future<WalletSummary> addMovement(Movement movement) async {
    await _simulateNetwork();
    _movements.insert(0, movement);
    _notifyListeners();
    return _snapshot();
  }

  @override
  Future<WalletSummary> removeMovement(String id) async {
    await _simulateNetwork();
    _movements.removeWhere((movement) => movement.id == id);
    _notifyListeners();
    return _snapshot();
  }

  /// Reto 2 (Sesión 05): Borrado lógico (soft delete)
  Future<WalletSummary> softDelete(String id) async {
    await _simulateNetwork();
    final index = _movements.indexWhere((m) => m.id == id);
    if (index != -1) {
      _movements[index] = _movements[index].copyWith(deletedAt: DateTime.now());
      _notifyListeners();
    }
    return _snapshot();
  }

  /// Reto 3 (Sesión 06): Restaurar movimiento borrado
  Future<WalletSummary> restoreMovement(String id) async {
    await _simulateNetwork();
    final index = _movements.indexWhere((m) => m.id == id);
    if (index != -1) {
      _movements[index] = _movements[index].copyWith(clearDeletedAt: true);
      _notifyListeners();
    }
    return _snapshot();
  }

  @override
  Future<WalletSummary> clearMovements() async {
    await _simulateNetwork();
    _movements.clear();
    _notifyListeners();
    return _snapshot();
  }

  /// Reto 1: Actualiza un movimiento en la lista sin cambiar su id ni posición relativa.
  @override
  Future<WalletSummary> updateMovement(Movement movement) async {
    await _simulateNetwork();
    final index = _movements.indexWhere((m) => m.id == movement.id);
    if (index != -1) {
      _movements[index] = movement;
      _notifyListeners();
    }
    return _snapshot();
  }

  void dispose() {
    _controller.close();
  }

  static final List<Movement> _demoMovements = <Movement>[
    Movement(
      id: 'tx-001',
      title: 'Sueldo de prácticas',
      category: 'Trabajo',
      amount: 1200,
      type: MovementType.income,
      date: DateTime(2026, 11, 2),
    ),
    Movement(
      id: 'tx-002',
      title: 'Beca de comedor',
      category: 'Beca',
      amount: 450,
      type: MovementType.income,
      date: DateTime(2026, 11, 3),
    ),
    Movement(
      id: 'tx-003',
      title: 'Venta de apuntes',
      category: 'Ingreso extra',
      amount: 120,
      type: MovementType.income,
      date: DateTime(2026, 11, 5),
    ),
    Movement(
      id: 'tx-004',
      title: 'Pensión universitaria',
      category: 'Educación',
      amount: 350,
      type: MovementType.expense,
      date: DateTime(2026, 11, 4),
    ),
    Movement(
      id: 'tx-005',
      title: 'Menú semanal',
      category: 'Alimentación',
      amount: 75.40,
      type: MovementType.expense,
      date: DateTime(2026, 11, 6),
    ),
    Movement(
      id: 'tx-006',
      title: 'Pasajes combi',
      category: 'Transporte',
      amount: 30,
      type: MovementType.expense,
      date: DateTime(2026, 11, 7),
    ),
    Movement(
      id: 'tx-007',
      title: 'Impresiones y copias',
      category: 'Materiales',
      amount: 40,
      type: MovementType.expense,
      date: DateTime(2026, 11, 8),
    ),
  ];
}
