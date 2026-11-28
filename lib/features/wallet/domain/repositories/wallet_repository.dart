import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

/// Contrato abstracto de la capa de dominio para el repositorio de la billetera.
///
/// Expone las operaciones CRUD completas y retorna siempre el [WalletSummary]
/// actualizado para que el BLoC emita directamente el nuevo estado sin lecturas
/// intermedias redundantes.
abstract interface class WalletRepository {
  /// Carga el resumen inicial con los movimientos persistidos.
  Future<WalletSummary> loadSummary();

  /// Registra un nuevo movimiento en la colección.
  Future<WalletSummary> addMovement(Movement movement);

  /// Elimina un movimiento por su identificador único (idempotente).
  Future<WalletSummary> removeMovement(String id);

  /// Limpia todos los movimientos de la billetera.
  Future<WalletSummary> clearMovements();

  /// Reto 1: Actualiza un movimiento existente conservando su posición.
  Future<WalletSummary> updateMovement(Movement movement);
}
