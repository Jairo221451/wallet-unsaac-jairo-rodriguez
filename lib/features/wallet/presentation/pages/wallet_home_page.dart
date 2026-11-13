import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/core/theme/theme_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/balance_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/balance_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/balance_card.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/firebase_status_card.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/movement_tile.dart';

class WalletHomePage extends StatelessWidget {
  const WalletHomePage({super.key, required this.firebaseStatus});

  final FirebaseStatus firebaseStatus;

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
          if (state is BalanceLoading || state is BalanceInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is BalanceFailure) {
            return Center(child: Text(state.message));
          }
          if (state is BalanceSuccess) {
            final summary = state.summary;
            return BlocBuilder<PrivacyCubit, PrivacyState>(
              builder: (context, privacyState) {
                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  children: [
                    BalanceCard(
                      summary: summary,
                      hideBalance: privacyState.hideBalance,
                      onTogglePrivacy: () => context.read<PrivacyCubit>().togglePrivacy(),
                      onSend: () => _showComingSoon(context, 'Transferencias'),
                      onReceive: () => _showComingSoon(context, 'Cobros'),
                    ),
                    const SizedBox(height: 16),
                    FirebaseStatusCard(status: firebaseStatus),
                  ],
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
