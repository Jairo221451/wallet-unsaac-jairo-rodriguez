import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/balance_state.dart';

/// `Cubit` que gestiona el ciclo de vida y la carga del resumen financiero.
///
/// Desacopla la pantalla del repositorio de datos, capturando excepciones de red
/// o I/O y emitiendo estados tipados e inmutables.
class BalanceCubit extends Cubit<BalanceState> {
  BalanceCubit({required this.repository}) : super(const BalanceInitial());

  final WalletRepository repository;

  /// Carga o recarga el resumen financiero desde el repositorio.
  Future<void> loadSummary() async {
    emit(const BalanceLoading());
    try {
      final summary = await repository.loadSummary();
      if (!isClosed) {
        emit(BalanceSuccess(summary));
      }
    } catch (e) {
      if (!isClosed) {
        emit(BalanceFailure(
          e is Exception
              ? 'No se pudo cargar el resumen financiero. Verifica tu conexión.'
              : 'Error inesperado al consultar los datos.',
        ));
      }
    }
  }
}
