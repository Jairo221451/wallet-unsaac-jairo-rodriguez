import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/features/auth/data/repositories/in_memory_auth_repository.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';

void main() {
  group('Auth Widgets (Sesión 03)', () {
    testWidgets('LoginPage muestra validación ante campos vacíos', (
      tester,
    ) async {
      final authRepo = InMemoryAuthRepository(
        latency: Duration.zero,
        startAuthenticated: false,
      );
      final walletRepo = InMemoryWalletRepository(latency: Duration.zero);

      await tester.pumpWidget(WalletApp(
        firebaseStatus: const FirebaseStatus.notConfigured(),
        authRepository: authRepo,
        repository: walletRepo,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Iniciar sesión'), findsOneWidget);
      await tester.tap(find.text('Iniciar sesión'));
      await tester.pumpAndSettle();

      expect(find.text('Ingrese su correo electrónico'), findsOneWidget);
      expect(find.text('Ingrese su contraseña'), findsOneWidget);
    });

    testWidgets('LoginPage inicia sesión correctamente con cuenta de demostración', (
      tester,
    ) async {
      final authRepo = InMemoryAuthRepository(
        latency: Duration.zero,
        startAuthenticated: false,
      );
      final walletRepo = InMemoryWalletRepository(latency: Duration.zero);

      await tester.pumpWidget(WalletApp(
        firebaseStatus: const FirebaseStatus.notConfigured(),
        authRepository: authRepo,
        repository: walletRepo,
      ));
      await tester.pumpAndSettle();

      // Ingresar credenciales demo
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Correo electrónico'),
        InMemoryAuthRepository.demoEmail,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Contraseña'),
        InMemoryAuthRepository.demoPassword,
      );

      await tester.tap(find.text('Iniciar sesión'));
      await tester.pumpAndSettle();

      // Debe abrir la billetera y mostrar saludo con nombre
      expect(find.text('Wallet UNSAAC'), findsOneWidget);
      expect(find.text('Hola, Jairo Rodriguez'), findsOneWidget);
    });

    testWidgets('LoginPage muestra SnackBar con error si las credenciales fallan', (
      tester,
    ) async {
      final authRepo = InMemoryAuthRepository(
        latency: Duration.zero,
        startAuthenticated: false,
      );
      final walletRepo = InMemoryWalletRepository(latency: Duration.zero);

      await tester.pumpWidget(WalletApp(
        firebaseStatus: const FirebaseStatus.notConfigured(),
        authRepository: authRepo,
        repository: walletRepo,
      ));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Correo electrónico'),
        'desconocido@unsaac.edu.pe',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Contraseña'),
        'incorrecta123',
      );

      await tester.tap(find.text('Iniciar sesión'));
      await tester.pumpAndSettle();

      expect(
        find.text('No existe ninguna cuenta registrada con este correo.'),
        findsOneWidget,
      );
    });

    testWidgets('Navegación al formulario de registro y creación exitosa de cuenta', (
      tester,
    ) async {
      final authRepo = InMemoryAuthRepository(
        latency: Duration.zero,
        startAuthenticated: false,
      );
      final walletRepo = InMemoryWalletRepository(latency: Duration.zero);

      await tester.pumpWidget(WalletApp(
        firebaseStatus: const FirebaseStatus.notConfigured(),
        authRepository: authRepo,
        repository: walletRepo,
      ));
      await tester.pumpAndSettle();

      // Tocar 'Regístrate aquí'
      await tester.ensureVisible(find.text('Regístrate aquí'));
      await tester.tap(find.text('Regístrate aquí'));
      await tester.pumpAndSettle();

      expect(find.text('Crear cuenta'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nombre y apellido'),
        'Ana Cusqueña',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Correo electrónico'),
        'ana@unsaac.edu.pe',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Contraseña (mínimo 6 caracteres)'),
        'wallet2026',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirmar contraseña'),
        'wallet2026',
      );

      await tester.tap(find.text('Crear mi cuenta'));
      await tester.pumpAndSettle();

      // Debe abrir la billetera con el nuevo usuario
      expect(find.text('Hola, Ana Cusqueña'), findsOneWidget);
    });
  });
}
