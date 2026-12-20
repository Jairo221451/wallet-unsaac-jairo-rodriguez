import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/navigation/app_router.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';
import 'package:wallet_unsaac/core/theme/theme_state.dart';
import 'package:wallet_unsaac/features/auth/data/repositories/firebase_auth_repository.dart';
import 'package:wallet_unsaac/features/auth/data/repositories/in_memory_auth_repository.dart';
import 'package:wallet_unsaac/features/auth/domain/repositories/auth_repository.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/firestore_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_cubit.dart';
import 'package:wallet_unsaac/features/weather/data/repositories/open_meteo_weather_repository.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_repository.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_bloc.dart';

/// Raíz de la aplicación Wallet UNSAAC gobernada por navegación declarativa con [GoRouter],
/// inyección de dependencias mediante [MultiRepositoryProvider] y [MultiBlocProvider].
class WalletApp extends StatefulWidget {
  const WalletApp({
    super.key,
    required this.firebaseStatus,
    this.repository,
    this.authRepository,
    this.weatherRepository,
    this.authBloc,
    this.themePreferences,
    this.initialThemeMode = ThemeMode.system,
    this.initialSeedColor = AppTheme.seed,
    this.bypassAuthGate = false,
    this.router,
  });

  final FirebaseStatus firebaseStatus;

  /// Permite inyectar repositorios de prueba para aislar tests sin red.
  final WalletRepository? repository;
  final AuthRepository? authRepository;
  final WeatherRepository? weatherRepository;
  final AuthBloc? authBloc;
  final ThemePreferences? themePreferences;
  final ThemeMode initialThemeMode;
  final Color initialSeedColor;
  final bool bypassAuthGate;
  final GoRouter? router;

  @override
  State<WalletApp> createState() => _WalletAppState();
}

class _WalletAppState extends State<WalletApp> {
  late final AuthRepository _authRepository;
  late final AuthBloc _authBloc;
  late final GoRouter _router;
  late final bool _ownsAuthBloc;
  late final bool _ownsRouter;

  @override
  void initState() {
    super.initState();
    _authRepository = widget.authRepository ??
        (widget.firebaseStatus.isReady
            ? _createFirebaseOrInMemory()
            : InMemoryAuthRepository());

    _ownsAuthBloc = widget.authBloc == null;
    _authBloc = widget.authBloc ??
        (AuthBloc(repository: _authRepository)..add(const AuthStarted()));

    _ownsRouter = widget.router == null;
    _router = widget.router ??
        createAppRouter(
          authBloc: _authBloc,
          firebaseStatus: widget.firebaseStatus,
          bypassAuthGate: widget.bypassAuthGate,
        );
  }

  static AuthRepository _createFirebaseOrInMemory() {
    try {
      return FirebaseAuthRepository();
    } catch (_) {
      return InMemoryAuthRepository();
    }
  }

  @override
  void dispose() {
    if (_ownsRouter) {
      _router.dispose();
    }
    if (_ownsAuthBloc) {
      _authBloc.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<WalletRepository>(
          create: (_) {
            if (widget.repository != null) return widget.repository!;
            if (widget.firebaseStatus.isReady) {
              try {
                return FirestoreWalletRepository();
              } catch (_) {
                return InMemoryWalletRepository();
              }
            }
            return InMemoryWalletRepository();
          },
        ),
        RepositoryProvider<AuthRepository>.value(
          value: _authRepository,
        ),
        RepositoryProvider<WeatherRepository>(
          create: (_) =>
              widget.weatherRepository ?? OpenMeteoWeatherRepository(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => ThemeCubit(
              initialMode: widget.initialThemeMode,
              initialSeedColor: widget.initialSeedColor,
              preferences: widget.themePreferences,
            ),
          ),
          BlocProvider(create: (_) => PrivacyCubit()),
          BlocProvider<AuthBloc>.value(value: _authBloc),
          BlocProvider(
            lazy: false,
            create: (context) => MovementsBloc(
              repository: context.read<WalletRepository>(),
            )..add(const MovementsStarted()),
          ),
          BlocProvider(
            create: (context) => WeatherBloc(
              repository: context.read<WeatherRepository>(),
            ),
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeState>(
          builder: (context, themeState) {
            return MaterialApp.router(
              title: 'Wallet UNSAAC',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light(seedColor: themeState.seedColor),
              darkTheme: AppTheme.dark(seedColor: themeState.seedColor),
              themeMode: themeState.mode,
              routerConfig: _router,
            );
          },
        ),
      ),
    );
  }
}
