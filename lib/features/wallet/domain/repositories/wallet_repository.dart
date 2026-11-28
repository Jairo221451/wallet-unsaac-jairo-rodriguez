import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

/// Contrato abstracto de la capa de dominio para el repositorio de la billetera.
///
/// Expone operaciones CRUD completas y flujos reactivos en tiempo real ([Stream])
/// desacoplados de la tecnología de persistencia subyacente.
abstract interface class WalletRepository {
  /// Carga el resumen puntual con los movimientos persistidos.
  Future<WalletSummary> loadSummary();

  /// Emite en tiempo real los cambios del resumen financiero (Sesión 05 / 06).
  Stream<WalletSummary> watchSummary();

  /// Reto 1 (Sesión 05): Emite los movimientos de un mes específico en tiempo real.
  Stream<WalletSummary> watchMonth(DateTime month);

  /// Registra un nuevo movimiento en la colección.
  Future<WalletSummary> addMovement(Movement movement);

  /// Elimina un movimiento por su identificador único (idempotente).
  Future<WalletSummary> removeMovement(String id);

  /// Limpia todos los movimientos de la billetera.
  Future<WalletSummary> clearMovements();

  /// Actualiza un movimiento existente conservando su identificador.
  Future<WalletSummary> updateMovement(Movement movement);
}
