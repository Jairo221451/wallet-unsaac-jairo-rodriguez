import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/navigation/app_routes.dart';
import 'package:wallet_unsaac/core/navigation/go_router_refresh_stream.dart';
import 'package:wallet_unsaac/core/navigation/route_error_page.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_state.dart';
import 'package:wallet_unsaac/features/auth/presentation/pages/login_page.dart';
import 'package:wallet_unsaac/features/auth/presentation/pages/register_page.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:wallet_unsaac/features/navigation/presentation/shell_scaffold.dart';
import 'package:wallet_unsaac/features/profile/presentation/pages/profile_page.dart';
import 'package:wallet_unsaac/features/splash/presentation/pages/splash_page.dart';
import 'package:wallet_unsaac/features/wallet/presentation/pages/movement_detail_page.dart';
import 'package:wallet_unsaac/features/wallet/presentation/pages/wallet_home_page.dart';

/// Crea y configura la instancia de [GoRouter] con matriz de control de acceso,
/// refresco reactivo vinculado al [AuthBloc] y soporte de rutas protegidas y públicas.
GoRouter createAppRouter({
  required AuthBloc authBloc,
  FirebaseStatus firebaseStatus = const FirebaseStatus.notConfigured(),
  String initialLocation = AppRoutes.splash,
  GlobalKey<NavigatorState>? rootNavigatorKey,
  bool bypassAuthGate = false,
}) {
  final rootKey = rootNavigatorKey ?? GlobalKey<NavigatorState>(debugLabel: 'root');
  final shellHomeKey = GlobalKey<NavigatorState>(debugLabel: 'shellHome');
  final shellDashboardKey = GlobalKey<NavigatorState>(debugLabel: 'shellDashboard');
  final shellProfileKey = GlobalKey<NavigatorState>(debugLabel: 'shellProfile');

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: bypassAuthGate ? AppRoutes.home : initialLocation,
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (BuildContext context, GoRouterState state) {
      if (bypassAuthGate) return null;

      final authState = authBloc.state;
      final location = state.matchedLocation;

      final isSplash = location == AppRoutes.splash;
      final isLogin = location == AppRoutes.login;
      final isRegister = location == AppRoutes.register;
      final isAuthRoute = isLogin || isRegister;

      // 1. Estado inicial de verificación de credenciales
      if (authState is AuthInitial) {
        return isSplash ? null : AppRoutes.splash;
      }

      // 2. Operación asíncrona de autenticación en progreso (no interrumpir formularios)
      if (authState is AuthLoading) {
        return null;
      }

      // 3. Usuario autenticado: no debe ver splash ni login/registro
      if (authState is AuthAuthenticated) {
        if (isSplash || isAuthRoute) {
          return AppRoutes.home;
        }
        return null;
      }

      // 4. Usuario no autenticado (o sesión expirada): redirigir a login desde rutas protegidas
      if (authState is AuthUnauthenticated) {
        if (!isAuthRoute) {
          return AppRoutes.login;
        }
        return null;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: AppRoutes.splashName,
        parentNavigatorKey: rootKey,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: AppRoutes.loginName,
        parentNavigatorKey: rootKey,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: AppRoutes.registerName,
        parentNavigatorKey: rootKey,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.movementDetail,
        name: AppRoutes.movementDetailName,
        parentNavigatorKey: rootKey,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return MovementDetailPage(movementId: id);
        },
      ),
      StatefulShellRoute.indexedStack(
        parentNavigatorKey: rootKey,
        builder: (context, state, navigationShell) {
          return ShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: shellHomeKey,
            routes: [
              GoRoute(
                path: AppRoutes.home,
                name: AppRoutes.homeName,
                builder: (context, state) =>
                    WalletHomePage(firebaseStatus: firebaseStatus),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: shellDashboardKey,
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                name: AppRoutes.dashboardName,
                builder: (context, state) => const DashboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: shellProfileKey,
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                name: AppRoutes.profileName,
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => RouteErrorPage(error: state.error),
  );
}
