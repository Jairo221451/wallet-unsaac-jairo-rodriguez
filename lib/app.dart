import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';
import 'package:wallet_unsaac/core/theme/theme_state.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/balance_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/pages/wallet_home_page.dart';

class _FailingWalletRepository implements WalletRepository {
  @override
  Future<WalletSummary> loadSummary() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    throw Exception('Error de red al consultar el resumen financiero');
  }
}

class _NeverCompletingWalletRepository implements WalletRepository {
  @override
  Future<WalletSummary> loadSummary() async {
    await Completer<void>().future;
    return const WalletSummary(movements: []);
  }
}

/// Raíz de la aplicación.
class WalletApp extends StatelessWidget {
  const WalletApp({
    super.key,
    required this.firebaseStatus,
    this.themePreferences,
    this.initialThemeMode = ThemeMode.system,
    this.initialSeedColor = AppTheme.seed,
  });

  final FirebaseStatus firebaseStatus;
  final ThemePreferences? themePreferences;
  final ThemeMode initialThemeMode;
  final Color initialSeedColor;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<WalletRepository>(
          create: (_) => InMemoryWalletRepository(),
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
            create: (context) =>
                BalanceCubit(repository: context.read<WalletRepository>())
                  ..loadSummary(),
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
              onGenerateRoute: (settings) {
                final routeName = settings.name ?? '/';
                return MaterialPageRoute<void>(
                  settings: settings,
                  builder: (ctx) {
                    return switch (routeName) {
                      '/dark' => BlocProvider(
                        create: (_) => ThemeCubit(
                          initialMode: ThemeMode.dark,
                          initialSeedColor: themeState.seedColor,
                          preferences: themePreferences,
                        ),
                        child: WalletHomePage(firebaseStatus: firebaseStatus),
                      ),
                      '/private' => BlocProvider(
                        create: (_) => PrivacyCubit(initialHideBalance: true),
                        child: WalletHomePage(firebaseStatus: firebaseStatus),
                      ),
                      '/loading' => BlocProvider(
                        create: (_) => BalanceCubit(
                          repository: _NeverCompletingWalletRepository(),
                        )..loadSummary(),
                        child: WalletHomePage(firebaseStatus: firebaseStatus),
                      ),
                      '/error' => BlocProvider(
                        create: (_) =>
                            BalanceCubit(repository: _FailingWalletRepository())
                              ..loadSummary(),
                        child: WalletHomePage(firebaseStatus: firebaseStatus),
                      ),
                      '/color_blue' => BlocProvider(
                        create: (_) => ThemeCubit(
                          initialMode: ThemeMode.light,
                          initialSeedColor: const Color(0xFF1565C0),
                          preferences: themePreferences,
                        ),
                        child: WalletHomePage(firebaseStatus: firebaseStatus),
                      ),
                      '/color_green_dark' => BlocProvider(
                        create: (_) => ThemeCubit(
                          initialMode: ThemeMode.dark,
                          initialSeedColor: const Color(0xFF2E7D32),
                          preferences: themePreferences,
                        ),
                        child: WalletHomePage(firebaseStatus: firebaseStatus),
                      ),
                      '/picker' => WalletHomePage(
                        firebaseStatus: firebaseStatus,
                        autoOpenPicker: true,
                      ),
                      _ => WalletHomePage(firebaseStatus: firebaseStatus),
                    };
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
