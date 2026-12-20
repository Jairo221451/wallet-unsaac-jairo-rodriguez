import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/core/navigation/app_router.dart';
import 'package:wallet_unsaac/core/navigation/app_routes.dart';
import 'package:wallet_unsaac/core/navigation/route_error_page.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/features/auth/data/repositories/in_memory_auth_repository.dart';
import 'package:wallet_unsaac/features/auth/domain/repositories/auth_repository.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:wallet_unsaac/features/profile/presentation/pages/profile_page.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/pages/movement_detail_page.dart';
import 'package:wallet_unsaac/features/weather/data/repositories/open_meteo_weather_repository.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_repository.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_bloc.dart';

void main() {
  Widget buildTestNavigationApp({
    required AuthBloc authBloc,
    required WalletRepository walletRepository,
    required AuthRepository authRepository,
    String initialLocation = AppRoutes.splash,
  }) {
    final router = createAppRouter(
      authBloc: authBloc,
      initialLocation: initialLocation,
    );

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<WalletRepository>.value(value: walletRepository),
        RepositoryProvider<AuthRepository>.value(value: authRepository),
        RepositoryProvider<WeatherRepository>(
          create: (_) => OpenMeteoWeatherRepository(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit()),
          BlocProvider(create: (_) => PrivacyCubit()),
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider(
            lazy: false,
            create: (context) => MovementsBloc(repository: walletRepository)
              ..add(const MovementsStarted()),
          ),
          BlocProvider(
            create: (context) => WeatherBloc(
              repository: context.read<WeatherRepository>(),
            ),
          ),
        ],
        child: MaterialApp.router(
          title: 'Wallet UNSAAC Navigation Test',
          theme: AppTheme.light(),
          routerConfig: router,
        ),
      ),
    );
  }

  group('Navegación declarativa y control de acceso (Sesión 04)', () {
    testWidgets('1. Usuario sin sesión es redirigido a /login al intentar acceder a /home', (
      tester,
    ) async {
      final authRepo = InMemoryAuthRepository(
        latency: Duration.zero,
        startAuthenticated: false,
      );
      final walletRepo = InMemoryWalletRepository(latency: Duration.zero);
      final authBloc = AuthBloc(repository: authRepo)..add(const AuthStarted());

      await tester.pumpWidget(buildTestNavigationApp(
        authBloc: authBloc,
        walletRepository: walletRepo,
        authRepository: authRepo,
        initialLocation: AppRoutes.home,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Iniciar sesión'), findsOneWidget);
      expect(find.text('Ingresa con tu correo y contraseña institucional'), findsOneWidget);
      expect(find.text('Saldo disponible'), findsNothing);

      authBloc.close();
    });

    testWidgets('2. Usuario autenticado es redirigido a /home al intentar acceder a /login', (
      tester,
    ) async {
      final authRepo = InMemoryAuthRepository(
        latency: Duration.zero,
        startAuthenticated: true,
      );
      final walletRepo = InMemoryWalletRepository(latency: Duration.zero);
      final authBloc = AuthBloc(repository: authRepo)..add(const AuthStarted());

      await tester.pumpWidget(buildTestNavigationApp(
        authBloc: authBloc,
        walletRepository: walletRepo,
        authRepository: authRepo,
        initialLocation: AppRoutes.login,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Saldo disponible'), findsOneWidget);
      expect(find.text('Billetera'), findsOneWidget);
      expect(find.text('Perfil'), findsOneWidget);
      expect(find.text('Ingresa con tu correo y contraseña institucional'), findsNothing);

      authBloc.close();
    });

    testWidgets('3. StatefulShellRoute conmuta entre Billetera y Perfil', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final authRepo = InMemoryAuthRepository(
        latency: Duration.zero,
        startAuthenticated: true,
      );
      final walletRepo = InMemoryWalletRepository(latency: Duration.zero);
      final authBloc = AuthBloc(repository: authRepo)..add(const AuthStarted());

      await tester.pumpWidget(buildTestNavigationApp(
        authBloc: authBloc,
        walletRepository: walletRepo,
        authRepository: authRepo,
        initialLocation: AppRoutes.home,
      ));
      await tester.pumpAndSettle();

      // Inicialmente en Billetera
      expect(find.text('Saldo disponible'), findsOneWidget);

      // Cambiar a pestaña Perfil en NavigationBar
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();

      expect(find.byType(ProfilePage), findsOneWidget);
      expect(find.text('Perfil de Usuario'), findsOneWidget);
      expect(find.text('Identificador de usuario (UID)'), findsOneWidget);

      // Volver a Billetera
      await tester.tap(find.text('Billetera'));
      await tester.pumpAndSettle();

      expect(find.text('Saldo disponible'), findsOneWidget);

      authBloc.close();
    });

    testWidgets('4. Cierre de sesión reactivo desde Perfil redirige a /login', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final authRepo = InMemoryAuthRepository(
        latency: Duration.zero,
        startAuthenticated: true,
      );
      final walletRepo = InMemoryWalletRepository(latency: Duration.zero);
      final authBloc = AuthBloc(repository: authRepo)..add(const AuthStarted());

      await tester.pumpWidget(buildTestNavigationApp(
        authBloc: authBloc,
        walletRepository: walletRepo,
        authRepository: authRepo,
        initialLocation: AppRoutes.profile,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Perfil de Usuario'), findsOneWidget);

      // Tocar botón de cierre de sesión
      await tester.tap(find.text('Cerrar sesión de Wallet'));
      await tester.pumpAndSettle();

      // Confirmar en el diálogo
      expect(find.text('¿Cerrar sesión?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Cerrar sesión'));
      await tester.pumpAndSettle();

      // GoRouter redirige reactivamente a /login
      expect(find.text('Iniciar sesión'), findsOneWidget);
      expect(find.text('Saldo disponible'), findsNothing);

      authBloc.close();
    });

    testWidgets('5. Ruta inexistente muestra RouteErrorPage y permite volver', (
      tester,
    ) async {
      final authRepo = InMemoryAuthRepository(
        latency: Duration.zero,
        startAuthenticated: true,
      );
      final walletRepo = InMemoryWalletRepository(latency: Duration.zero);
      final authBloc = AuthBloc(repository: authRepo)..add(const AuthStarted());

      await tester.pumpWidget(buildTestNavigationApp(
        authBloc: authBloc,
        walletRepository: walletRepo,
        authRepository: authRepo,
        initialLocation: '/ruta-que-no-existe-xyz',
      ));
      await tester.pumpAndSettle();

      expect(find.byType(RouteErrorPage), findsOneWidget);
      expect(find.text('Página no encontrada'), findsOneWidget);

      // Botón volver a la billetera
      await tester.tap(find.text('Volver a la billetera'));
      await tester.pumpAndSettle();

      expect(find.text('Saldo disponible'), findsOneWidget);

      authBloc.close();
    });

    testWidgets('Reto 1: Deep linking a /movement/:id muestra MovementDetailPage', (
      tester,
    ) async {
      final authRepo = InMemoryAuthRepository(
        latency: Duration.zero,
        startAuthenticated: true,
      );
      final walletRepo = InMemoryWalletRepository(latency: Duration.zero);
      final authBloc = AuthBloc(repository: authRepo)..add(const AuthStarted());

      await tester.pumpWidget(buildTestNavigationApp(
        authBloc: authBloc,
        walletRepository: walletRepo,
        authRepository: authRepo,
        initialLocation: '/movement/tx-001',
      ));
      await tester.pumpAndSettle();

      expect(find.byType(MovementDetailPage), findsOneWidget);
      expect(find.text('Detalle de Movimiento'), findsOneWidget);
      expect(find.text('Sueldo de prácticas'), findsOneWidget);
      expect(find.text('tx-001'), findsOneWidget);
      expect(find.text('+ S/ 1,200.00'), findsOneWidget);

      authBloc.close();
    });

    testWidgets('Reto 1 (Validación ID): Movimiento inexistente muestra vista amigable', (
      tester,
    ) async {
      final authRepo = InMemoryAuthRepository(
        latency: Duration.zero,
        startAuthenticated: true,
      );
      final walletRepo = InMemoryWalletRepository(latency: Duration.zero);
      final authBloc = AuthBloc(repository: authRepo)..add(const AuthStarted());

      await tester.pumpWidget(buildTestNavigationApp(
        authBloc: authBloc,
        walletRepository: walletRepo,
        authRepository: authRepo,
        initialLocation: '/movement/id-inexistente-999',
      ));
      await tester.pumpAndSettle();

      expect(find.text('Movimiento no encontrado'), findsOneWidget);
      expect(find.text('Volver a la billetera'), findsOneWidget);

      authBloc.close();
    });

    testWidgets('Reto 2: Sesión expirada muestra banner de aviso en LoginPage', (
      tester,
    ) async {
      final authRepo = InMemoryAuthRepository(
        latency: Duration.zero,
        startAuthenticated: true,
      );
      final walletRepo = InMemoryWalletRepository(latency: Duration.zero);
      final authBloc = AuthBloc(repository: authRepo)..add(const AuthStarted());

      await tester.pumpWidget(buildTestNavigationApp(
        authBloc: authBloc,
        walletRepository: walletRepo,
        authRepository: authRepo,
        initialLocation: AppRoutes.home,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Saldo disponible'), findsOneWidget);

      // Simular expiración de sesión
      authBloc.add(const AuthSessionExpiredDetected());
      await tester.pumpAndSettle();

      expect(find.text('Iniciar sesión'), findsOneWidget);
      expect(
        find.text('Tu sesión ha expirado. Vuelve a iniciar sesión para continuar.'),
        findsOneWidget,
      );

      authBloc.close();
    });
  });
}
