import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/features/auth/data/repositories/in_memory_auth_repository.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';

/// Prueba de integración extremo a extremo (Sesión 09 - Entregable D5):
/// Verifica el flujo crítico completo Login -> Billetera -> Panel Financiero.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Flujo crítico E2E: Login -> Billetera -> Panel Financiero', (
    tester,
  ) async {
    final authRepo = InMemoryAuthRepository(
      latency: Duration.zero,
      startAuthenticated: false,
    );
    final walletRepo = InMemoryWalletRepository(latency: Duration.zero);

    await tester.pumpWidget(
      WalletApp(
        firebaseStatus: const FirebaseStatus.notConfigured(),
        authRepository: authRepo,
        repository: walletRepo,
      ),
    );
    await tester.pumpAndSettle();

    // 1. Pantalla de inicio de sesión
    expect(find.text('Iniciar sesión'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'estudiante@unsaac.edu.pe',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'wallet123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Iniciar sesión'));
    await tester.pumpAndSettle();

    // 2. Acceso exitoso a la Billetera
    expect(find.text('Saldo disponible'), findsOneWidget);
    expect(find.text('Clima en Cusco'), findsOneWidget);

    // 3. Navegación a la pestaña Panel Financiero (/dashboard)
    await tester.tap(find.text('Panel'));
    await tester.pumpAndSettle();

    expect(find.text('Panel Financiero'), findsOneWidget);
    expect(find.text('Resumen analítico'), findsOneWidget);
  });
}
