import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';
import 'package:wallet_unsaac/core/theme/theme_state.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/pages/wallet_home_page.dart';

/// Raíz de la aplicación Wallet UNSAAC.
///
/// Configura la inyección de dependencias mediante [MultiRepositoryProvider]
/// y [MultiBlocProvider], garantizando que [MovementsBloc] arranque con carga inmediata.
class WalletApp extends StatelessWidget {
  const WalletApp({
    super.key,
    required this.firebaseStatus,
    this.repository,
    this.themePreferences,
    this.initialThemeMode = ThemeMode.system,
    this.initialSeedColor = AppTheme.seed,
  });

  final FirebaseStatus firebaseStatus;

  /// Reto 3: Permite inyectar un repositorio mock para probar caminos de fallo sin Firebase.
  final WalletRepository? repository;
  final ThemePreferences? themePreferences;
  final ThemeMode initialThemeMode;
  final Color initialSeedColor;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<WalletRepository>(
          create: (_) => repository ?? InMemoryWalletRepository(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => ThemeCubit(
              initialMode: initialThemeMode,
              initialSeedColor: initialSeedColor,
              preferences: themePreferences,
            ),
          ),
          BlocProvider(create: (_) => PrivacyCubit()),
          BlocProvider(
            lazy: false,
            create: (context) => MovementsBloc(
              repository: context.read<WalletRepository>(),
            )..add(const MovementsStarted()),
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeState>(
          builder: (context, themeState) {
            return MaterialApp(
              title: 'Wallet UNSAAC',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light(seedColor: themeState.seedColor),
              darkTheme: AppTheme.dark(seedColor: themeState.seedColor),
              themeMode: themeState.mode,
              home: WalletHomePage(firebaseStatus: firebaseStatus),
            );
          },
        ),
      ),
    );
  }
}
