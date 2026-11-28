import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/data/mappers/movement_firestore_mapper.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

void main() {
  group('MovementFirestoreMapper (Sesión 05)', () {
    test('toMap serializa un Movement con tipos exactos de Firestore', () {
      final date = DateTime(2026, 11, 20, 14, 30);
      final movement = Movement(
        id: 'tx-100',
        title: 'Almuerzo universitario',
        category: 'Alimentación',
        amount: 15.50,
        type: MovementType.expense,
        date: date,
      );

      final map = MovementFirestoreMapper.toMap(movement);

      expect(map['title'], 'Almuerzo universitario');
      expect(map['category'], 'Alimentación');
      expect(map['amount'], 15.50);
      expect(map['type'], 'expense');
      expect(map['date'], isA<Timestamp>());
      expect((map['date'] as Timestamp).toDate(), date);
      expect(map.containsKey('deletedAt'), isFalse);
    });

    test('toMap incluye deletedAt cuando está presente (Reto 2)', () {
      final date = DateTime(2026, 11, 20);
      final deleted = DateTime(2026, 11, 21);
      final movement = Movement(
        id: 'tx-101',
        title: 'Gasto anulado',
        category: 'Varios',
        amount: 20.0,
        type: MovementType.expense,
        date: date,
        deletedAt: deleted,
      );

      final map = MovementFirestoreMapper.toMap(movement);

      expect(map['deletedAt'], isA<Timestamp>());
      expect((map['deletedAt'] as Timestamp).toDate(), deleted);
    });

    test('fromMap reconstruye un Movement tolerando campos ausentes', () {
      final timestamp = Timestamp.fromDate(DateTime(2026, 11, 15, 10, 0));
      final data = {
        'title': 'Beca UNSAAC',
        'category': 'Estudios',
        'amount': 400,
        'type': 'income',
        'date': timestamp,
      };

      final movement = MovementFirestoreMapper.fromMap('tx-doc-55', data);

      expect(movement.id, 'tx-doc-55');
      expect(movement.title, 'Beca UNSAAC');
      expect(movement.category, 'Estudios');
      expect(movement.amount, 400.0);
      expect(movement.type, MovementType.income);
      expect(movement.isIncome, isTrue);
      expect(movement.date, timestamp.toDate());
      expect(movement.isDeleted, isFalse);
    });
  });
}
