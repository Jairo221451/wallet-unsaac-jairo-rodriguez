import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Mapeador bidireccional entre la entidad de dominio [Movement] y documentos de Cloud Firestore.
///
/// Convierte [DateTime] a [Timestamp] y preserva el identificador del documento sin
/// contaminar las entidades del dominio con dependencias de Firebase.
abstract final class MovementFirestoreMapper {
  /// Convierte un [DocumentSnapshot] de Firestore en una entidad [Movement].
  static Movement fromSnapshot(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data() ?? {};
    return fromMap(snapshot.id, data);
  }

  /// Convierte un mapa de datos en una entidad [Movement].
  static Movement fromMap(String id, Map<String, dynamic> data) {
    final title = data['title'] as String? ?? '';
    final category = data['category'] as String? ?? 'General';
    final amount = (data['amount'] as num?)?.toDouble() ?? 0.0;
    final typeStr = data['type'] as String? ?? 'expense';
    final type = typeStr == 'income' ? MovementType.income : MovementType.expense;

    DateTime date;
    final rawDate = data['date'];
    if (rawDate is Timestamp) {
      date = rawDate.toDate();
    } else if (rawDate is String) {
      date = DateTime.tryParse(rawDate) ?? DateTime.now();
    } else {
      date = DateTime.now();
    }

    DateTime? deletedAt;
    final rawDeletedAt = data['deletedAt'];
    if (rawDeletedAt is Timestamp) {
      deletedAt = rawDeletedAt.toDate();
    }

    return Movement(
      id: id,
      title: title,
      category: category,
      amount: amount,
      type: type,
      date: date,
      deletedAt: deletedAt,
    );
  }

  /// Serializa un [Movement] a formato Map compatible con Firestore.
  static Map<String, dynamic> toMap(Movement movement) {
    return {
      'title': movement.title,
      'category': movement.category,
      'amount': movement.amount,
      'type': movement.isIncome ? 'income' : 'expense',
      'date': Timestamp.fromDate(movement.date),
      if (movement.deletedAt != null)
        'deletedAt': Timestamp.fromDate(movement.deletedAt!),
    };
  }
}
