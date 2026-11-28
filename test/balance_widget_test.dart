import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/balance_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/pages/wallet_home_page.dart';

class TestWalletRepository implements WalletRepository {
  TestWalletRepository({required this.shouldFail});

  bool shouldFail;

  @override
  Future<WalletSummary> loadSummary() async {
    if (shouldFail) {
      throw Exception('Fallo simulado');
    }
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

void main() {
  Widget buildTestApp({required WalletRepository repository}) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<WalletRepository>.value(value: repository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit()),
          BlocProvider(create: (_) => PrivacyCubit()),
          BlocProvider(
            create: (_) => BalanceCubit(repository: repository)..loadSummary(),
          ),
          BlocProvider(
            lazy: false,
            create: (_) => MovementsBloc(repository: repository)
              ..add(const MovementsStarted()),
          ),
        ],
        child: const MaterialApp(
          home: WalletHomePage(firebaseStatus: FirebaseStatus.notConfigured()),
        ),
      ),
    );
  }

  testWidgets('muestra indicador de carga y luego el resumen exitoso', (
    tester,
  ) async {
    final repo = TestWalletRepository(shouldFail: false);
    await tester.pumpWidget(buildTestApp(repository: repo));

    // Al inicio está cargando
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();

    // Luego del éxito muestra el saldo
    expect(find.text('Saldo disponible'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('muestra vista de error con botón de reintento si el repositorio falla', (
    tester,
  ) async {
    final repo = TestWalletRepository(shouldFail: true);
    await tester.pumpWidget(buildTestApp(repository: repo));

    await tester.pumpAndSettle();

    // Muestra vista de error y botón Reintentar
    expect(find.byIcon(Icons.cloud_off_rounded), findsOneWidget);
    expect(find.text('Reintentar'), findsWidgets);

    // Al solucionar el fallo y presionar Reintentar, se recupera
    repo.shouldFail = false;
    await tester.tap(find.widgetWithText(FilledButton, 'Reintentar').first);
    await tester.pumpAndSettle();

    expect(find.text('Saldo disponible'), findsOneWidget);
    expect(find.byIcon(Icons.cloud_off_rounded), findsNothing);
  });
}
