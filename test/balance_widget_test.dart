import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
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
}

void main() {
  Widget buildTestApp({required WalletRepository repository}) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()),
        BlocProvider(create: (_) => PrivacyCubit()),
        BlocProvider(
          create: (_) => BalanceCubit(repository: repository)..loadSummary(),
        ),
      ],
      child: const MaterialApp(
        home: WalletHomePage(firebaseStatus: FirebaseStatus.notConfigured()),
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
    expect(find.text('Reintentar'), findsOneWidget);

    // Al solucionar el fallo y presionar Reintentar, se recupera
    repo.shouldFail = false;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.text('Saldo disponible'), findsOneWidget);
    expect(find.text('Reintentar'), findsNothing);
  });
}
