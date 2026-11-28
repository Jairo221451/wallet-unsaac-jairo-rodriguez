import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_state.dart';
import 'package:wallet_unsaac/features/auth/presentation/pages/login_page.dart';
import 'package:wallet_unsaac/features/wallet/presentation/pages/wallet_home_page.dart';

/// Puerta de autenticación reactiva que decide qué pantalla presentar
/// en función del estado emitido por AuthBloc.
class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    required this.firebaseStatus,
  });

  final FirebaseStatus firebaseStatus;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) {
        // Escucha cambios de mensaje de error para desplegar SnackBar
        if (current is AuthUnauthenticated && current.message != null) {
          return previous is! AuthUnauthenticated ||
              previous.message != current.message;
        }
        if (current is AuthAuthenticated && current.message != null) {
          return previous is! AuthAuthenticated ||
              previous.message != current.message;
        }
        return false;
      },
      listener: (context, state) {
        final message = switch (state) {
          AuthUnauthenticated(:final message) => message,
          AuthAuthenticated(:final message) => message,
          _ => null,
        };

        if (message != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        buildWhen: (previous, current) => current is! AuthLoading,
        builder: (context, state) {
          return switch (state) {
            AuthAuthenticated() => WalletHomePage(firebaseStatus: firebaseStatus),
            AuthUnauthenticated() => const LoginPage(),
            AuthInitial() || AuthLoading() => const _AuthSplash(),
          };
        },
      ),
    );
  }
}

class _AuthSplash extends StatelessWidget {
  const _AuthSplash();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.account_balance_wallet_rounded,
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Verificando sesión...',
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
