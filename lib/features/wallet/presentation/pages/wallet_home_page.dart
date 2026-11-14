import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/core/theme/theme_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/balance_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/balance_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/balance_card.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/firebase_status_card.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/movement_tile.dart';

/// Pantalla principal de Wallet UNSAAC (Sesión 1).
class WalletHomePage extends StatefulWidget {
  const WalletHomePage({
    super.key,
    required this.firebaseStatus,
    this.autoOpenPicker = false,
  });

  final FirebaseStatus firebaseStatus;
  final bool autoOpenPicker;

  @override
  State<WalletHomePage> createState() => _WalletHomePageState();
}

class _WalletHomePageState extends State<WalletHomePage> {
  @override
  void initState() {
    super.initState();
    if (widget.autoOpenPicker) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showSeedColorPicker(context);
      });
    }
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$feature se habilita en la Sesión 2.'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _showSeedColorPicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (bottomSheetContext) {
        return BlocBuilder<ThemeCubit, ThemeState>(
          builder: (context, themeState) {
            final theme = Theme.of(context);
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Personalizar color semilla',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Material 3 genera automáticamente la paleta armónica a partir del color seleccionado.',
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (final option in AppTheme.availableSeeds) ...[
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: option.color,
                          child: themeState.seedColor == option.color
                              ? const Icon(
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: 20,
                                )
                              : null,
                        ),
                        title: Text(
                          option.name,
                          style: TextStyle(
                            fontWeight: themeState.seedColor == option.color
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                        trailing: themeState.seedColor == option.color
                            ? Icon(
                                Icons.radio_button_checked_rounded,
                                color: theme.colorScheme.primary,
                              )
                            : const Icon(Icons.radio_button_off_rounded),
                        onTap: () {
                          context.read<ThemeCubit>().setSeedColor(option.color);
                          Navigator.pop(bottomSheetContext);
                        },
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            Icon(
              Icons.account_balance_wallet_rounded,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
            const Text(
              'Wallet UNSAAC',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Personalizar color de tema',
            icon: const Icon(Icons.palette_outlined),
            onPressed: () => _showSeedColorPicker(context),
          ),
          BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, state) {
              final (icon, tooltip) = switch (state.mode) {
                ThemeMode.light => (
                  Icons.light_mode_rounded,
                  'Modo actual: Claro (tocar para cambiar a Oscuro)',
                ),
                ThemeMode.dark => (
                  Icons.dark_mode_rounded,
                  'Modo actual: Oscuro (tocar para cambiar a Sistema)',
                ),
                ThemeMode.system => (
                  Icons.brightness_auto_rounded,
                  'Modo actual: Sistema (tocar para cambiar a Claro)',
                ),
              };

              return IconButton(
                tooltip: tooltip,
                icon: Icon(icon),
                onPressed: () => context.read<ThemeCubit>().cycleMode(),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: BlocBuilder<BalanceCubit, BalanceState>(
        builder: (context, state) {
          return switch (state) {
            BalanceInitial() || BalanceLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            BalanceFailure(:final message) => _ErrorView(
              message: message,
              onRetry: () => context.read<BalanceCubit>().loadSummary(),
            ),
            BalanceSuccess(:final summary) =>
              BlocBuilder<PrivacyCubit, PrivacyState>(
                builder: (context, privacyState) {
                  return RefreshIndicator(
                    onRefresh: () => context.read<BalanceCubit>().loadSummary(),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                      children: [
                        Text(
                          'Hola, estudiante UNSAAC',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Este es el resumen de tus finanzas en noviembre de 2026.',
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 20),
                        BalanceCard(
                          summary: summary,
                          hideBalance: privacyState.hideBalance,
                          onTogglePrivacy: () =>
                              context.read<PrivacyCubit>().togglePrivacy(),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.tonalIcon(
                                onPressed: () => _showComingSoon(
                                  context,
                                  'Registrar ingreso',
                                ),
                                icon: const Icon(Icons.add_rounded),
                                label: const Text('Ingreso'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _showComingSoon(
                                  context,
                                  'Registrar egreso',
                                ),
                                icon: const Icon(Icons.remove_rounded),
                                label: const Text('Egreso'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Últimos movimientos',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => _showComingSoon(
                                context,
                                'El historial completo',
                              ),
                              child: const Text('Ver todos'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        if (summary.isEmpty)
                          const _EmptyMovements()
                        else
                          for (final movement in summary.movements) ...[
                            MovementTile(
                              movement: movement,
                              hideAmount: privacyState.hideBalance,
                            ),
                            const SizedBox(height: 10),
                          ],
                        const SizedBox(height: 12),
                        FirebaseStatusCard(status: widget.firebaseStatus),
                        const SizedBox(height: 16),
                        Center(
                          child: Text(
                            'Datos de demostración · Wallet UNSAAC 1.0.0',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          };
        },
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 56, color: scheme.error),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Revisa la conexión y vuelve a intentarlo.',
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyMovements extends StatelessWidget {
  const _EmptyMovements();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 40,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            const Text('Todavía no registraste movimientos.'),
          ],
        ),
      ),
    );
  }
}
