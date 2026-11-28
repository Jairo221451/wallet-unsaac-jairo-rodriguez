import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/balance_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/balance_state.dart';

class MockSuccessWalletRepository implements WalletRepository {
  @override
  Future<WalletSummary> loadSummary() async {
    return const WalletSummary(movements: []);
  }

  @override
  Future<WalletSummary> addMovement(Movement movement) async =>
      const WalletSummary(movements: []);

  @override
  Future<WalletSummary> clearMovements() async =>
      const WalletSummary(movements: []);

  @override
  Future<WalletSummary> removeMovement(String id) async =>
      const WalletSummary(movements: []);

  @override
  Future<WalletSummary> updateMovement(Movement movement) async =>
      const WalletSummary(movements: []);

  @override
  Stream<WalletSummary> watchSummary() => Stream.fromFuture(loadSummary());

  @override
  Stream<WalletSummary> watchMonth(DateTime month) => Stream.fromFuture(loadSummary());
}

class MockFailingWalletRepository implements WalletRepository {
  int attempts = 0;
  bool failOnce = false;

  MockFailingWalletRepository({this.failOnce = false});

  @override
  Future<WalletSummary> loadSummary() async {
    attempts++;
    if (failOnce && attempts > 1) {
      return const WalletSummary(movements: []);
    }
    throw Exception('Error simulado de conexión');
  }

  @override
  Future<WalletSummary> addMovement(Movement movement) async =>
      throw Exception('Fallo al agregar');

  @override
  Future<WalletSummary> clearMovements() async =>
      throw Exception('Fallo al limpiar');

  @override
  Future<WalletSummary> removeMovement(String id) async =>
      throw Exception('Fallo al eliminar');

  @override
  Future<WalletSummary> updateMovement(Movement movement) async =>
      throw Exception('Fallo al actualizar');

  @override
  Stream<WalletSummary> watchSummary() => Stream.fromFuture(loadSummary());

  @override
  Stream<WalletSummary> watchMonth(DateTime month) => Stream.fromFuture(loadSummary());
}

void main() {
  group('BalanceCubit', () {
    test('inicia en BalanceInitial', () {
      final cubit = BalanceCubit(repository: MockSuccessWalletRepository());
      expect(cubit.state, const BalanceInitial());
    });

    blocTest<BalanceCubit, BalanceState>(
      'loadSummary emite [BalanceLoading, BalanceSuccess] cuando el repositorio responde',
      build: () => BalanceCubit(repository: MockSuccessWalletRepository()),
      act: (cubit) => cubit.loadSummary(),
      expect: () => [
        const BalanceLoading(),
        const BalanceSuccess(WalletSummary(movements: [])),
      ],
    );

    blocTest<BalanceCubit, BalanceState>(
      'loadSummary emite [BalanceLoading, BalanceFailure] cuando el repositorio falla',
      build: () => BalanceCubit(repository: MockFailingWalletRepository()),
      act: (cubit) => cubit.loadSummary(),
      expect: () => [
        const BalanceLoading(),
        isA<BalanceFailure>().having(
          (f) => f.message,
          'message',
          contains('No se pudo cargar el resumen financiero'),
        ),
      ],
    );

    blocTest<BalanceCubit, BalanceState>(
      'el reintento vuelve a consultar el repositorio y alcanza el éxito',
      build: () => BalanceCubit(
        repository: MockFailingWalletRepository(failOnce: true),
      ),
      act: (cubit) async {
        await cubit.loadSummary(); // 1st attempt fails
        await cubit.loadSummary(); // 2nd attempt succeeds
      },
      expect: () => [
        const BalanceLoading(),
        isA<BalanceFailure>(),
        const BalanceLoading(),
        const BalanceSuccess(WalletSummary(movements: [])),
      ],
    );
  });
}
