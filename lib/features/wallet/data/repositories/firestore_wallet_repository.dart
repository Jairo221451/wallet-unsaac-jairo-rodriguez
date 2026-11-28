import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wallet_unsaac/features/wallet/data/mappers/movement_firestore_mapper.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';

/// Implementación del repositorio de billetera respaldado por Cloud Firestore (Sesión 05).
///
/// Gestiona la subcolección `users/{uid}/transactions` asegurando aislamiento estricto
/// de datos por usuario autenticado, sincronización reactiva en tiempo real mediante
/// snapshots y persistencia local sin conexión (caché de Firestore).
class FirestoreWalletRepository implements WalletRepository {
  FirestoreWalletRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  String get _currentUid {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No hay un usuario autenticado para acceder a Firestore');
    }
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> _userTransactionsRef([String? uid]) {
    final targetUid = uid ?? _currentUid;
    return _firestore
        .collection('users')
        .doc(targetUid)
        .collection('transactions');
  }

  @override
  Stream<WalletSummary> watchSummary() {
    return _auth.authStateChanges().asyncExpand((user) {
      if (user == null) {
        return Stream.value(const WalletSummary(movements: []));
      }
      return _userTransactionsRef(user.uid)
          .orderBy('date', descending: true)
          .snapshots()
          .map((snapshot) {
        final movements = snapshot.docs
            .map((doc) => MovementFirestoreMapper.fromSnapshot(doc))
            .where((m) => !m.isDeleted)
            .toList();
        return WalletSummary(movements: movements);
      });
    });
  }

  /// Reto 1 (Sesión 05): Consulta y stream filtrado por rango mensual.
  @override
  Stream<WalletSummary> watchMonth(DateTime month) {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1);

    return _auth.authStateChanges().asyncExpand((user) {
      if (user == null) {
        return Stream.value(const WalletSummary(movements: []));
      }
      return _userTransactionsRef(user.uid)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
          .where('date', isLessThan: Timestamp.fromDate(end))
          .orderBy('date', descending: true)
          .snapshots()
          .map((snapshot) {
        final movements = snapshot.docs
            .map((doc) => MovementFirestoreMapper.fromSnapshot(doc))
            .where((m) => !m.isDeleted)
            .toList();
        return WalletSummary(movements: movements);
      });
    });
  }

  @override
  Future<WalletSummary> loadSummary() async {
    final user = _auth.currentUser;
    if (user == null) {
      return const WalletSummary(movements: []);
    }
    final snapshot = await _userTransactionsRef(user.uid)
        .orderBy('date', descending: true)
        .get();

    final movements = snapshot.docs
        .map((doc) => MovementFirestoreMapper.fromSnapshot(doc))
        .where((m) => !m.isDeleted)
        .toList();
    return WalletSummary(movements: movements);
  }

  @override
  Future<WalletSummary> addMovement(Movement movement) async {
    final docRef = _userTransactionsRef().doc(movement.id);
    await docRef.set(MovementFirestoreMapper.toMap(movement));
    return loadSummary();
  }

  @override
  Future<WalletSummary> updateMovement(Movement movement) async {
    final docRef = _userTransactionsRef().doc(movement.id);
    await docRef.set(
      MovementFirestoreMapper.toMap(movement),
      SetOptions(merge: true),
    );
    return loadSummary();
  }

  @override
  Future<WalletSummary> removeMovement(String id) async {
    await _userTransactionsRef().doc(id).delete();
    return loadSummary();
  }

  /// Reto 2 (Sesión 05): Borrado lógico conservando el documento en base de datos.
  Future<WalletSummary> softDelete(String id) async {
    await _userTransactionsRef().doc(id).update({
      'deletedAt': Timestamp.fromDate(DateTime.now()),
    });
    return loadSummary();
  }

  /// Reto 3 (Sesión 06): Restaurar movimiento borrado lógicamente.
  Future<WalletSummary> restoreMovement(String id) async {
    await _userTransactionsRef().doc(id).update({
      'deletedAt': FieldValue.delete(),
    });
    return loadSummary();
  }

  @override
  Future<WalletSummary> clearMovements() async {
    final snapshot = await _userTransactionsRef().get();
    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
    return const WalletSummary(movements: []);
  }
}
