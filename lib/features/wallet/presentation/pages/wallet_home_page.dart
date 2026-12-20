import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/navigation/app_routes.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/core/theme/theme_state.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_state.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/balance_card.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/firebase_status_card.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/movement_tile.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_bloc.dart';
import 'package:wallet_unsaac/features/weather/presentation/widgets/weather_card.dart';

/// Pantalla principal reactiva gobernada íntegramente por MovementsBloc (Sesión 2).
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
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.autoOpenPicker) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showSeedColorPicker(context);
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  /// Reto 1: Formulario mínimo para editar título y monto del movimiento.
  Future<void> _showEditDialog(BuildContext context, Movement movement) async {
    final titleController = TextEditingController(text: movement.title);
    final amountController =
        TextEditingController(text: movement.amount.toStringAsFixed(2));
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: const Text('Editar movimiento'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Título o concepto',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) =>
                      (value == null || value.trim().isEmpty)
                          ? 'Ingrese un concepto'
                          : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: amountController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Monto (S/)',
                    prefixText: 'S/ ',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Ingrese el monto';
                    }
                    final parsed = double.tryParse(value.replaceAll(',', '.'));
                    if (parsed == null || parsed <= 0) {
                      return 'Monto inválido (> 0)';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.pop(dialogCtx, true);
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      final parsedAmount =
          double.parse(amountController.text.replaceAll(',', '.'));
      final updated = movement.copyWith(
        title: titleController.text.trim(),
        amount: parsedAmount,
      );
      context.read<MovementsBloc>().add(MovementUpdated(updated));
    }
  }

  /// Diálogo para registrar un ingreso o egreso interactivo.
  Future<void> _showAddDialog(BuildContext context,
      {required MovementType type}) async {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: Text(type == MovementType.income
              ? 'Registrar Ingreso'
              : 'Registrar Egreso'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Concepto',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) =>
                      (value == null || value.trim().isEmpty)
                          ? 'Ingrese un concepto'
                          : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: amountController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Monto (S/)',
                    prefixText: 'S/ ',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Ingrese el monto';
                    }
                    final parsed = double.tryParse(value.replaceAll(',', '.'));
                    if (parsed == null || parsed <= 0) {
                      return 'Monto inválido (> 0)';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.pop(dialogCtx, true);
                }
              },
              child: const Text('Registrar'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      final parsedAmount =
          double.parse(amountController.text.replaceAll(',', '.'));
      final movement = Movement(
        id: 'tx-${DateTime.now().microsecondsSinceEpoch}',
        title: titleController.text.trim(),
        category: type == MovementType.income ? 'Ingreso extra' : 'Gasto vario',
        amount: parsedAmount,
        type: type,
        date: DateTime.now(),
      );
      context.read<MovementsBloc>().add(MovementAdded(movement));
    }
  }

  Future<void> _confirmDelete(BuildContext context, String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Eliminar movimiento?'),
        content: const Text(
          'Esta acción quitará el movimiento de tu billetera y recalculará el saldo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final bloc = context.read<MovementsBloc>();
      final messenger = ScaffoldMessenger.of(context);
      final currentState = bloc.state;
      Movement? deletedMovement;
      if (currentState is MovementsReady) {
        for (final m in currentState.summary.movements) {
          if (m.id == id) {
            deletedMovement = m;
            break;
          }
        }
      }

      bloc.add(MovementRemoved(id));

      if (deletedMovement != null) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('Movimiento "${deletedMovement.title}" eliminado'),
              action: SnackBarAction(
                label: 'Deshacer',
                onPressed: () {
                  bloc.add(MovementRestored(deletedMovement!));
                },
              ),
              duration: const Duration(seconds: 4),
            ),
          );
      }
    }
  }

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Vaciar historial?'),
        content: const Text(
          'Se eliminarán todos los movimientos registrados.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Vaciar todo'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<MovementsBloc>().add(const MovementsCleared());
    }
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Cerrar sesión?'),
        content: const Text(
          'Deberás volver a ingresar tus credenciales para acceder a tu billetera.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        context.read<AuthBloc>().add(const AuthLogoutRequested());
      } catch (_) {
        // En tests unitarios sin AuthBloc inyectado
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          mainAxisSize: MainAxisSize.min,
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
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => _confirmSignOut(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      // Reto 3: BlocListener que escucha fallos nuevos y despliega SnackBar con reintento
      body: BlocListener<MovementsBloc, MovementsState>(
        listenWhen: (previous, current) =>
            current is MovementsFailure && previous != current,
        listener: (context, state) {
          if (state is MovementsFailure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  action: SnackBarAction(
                    label: 'Reintentar',
                    onPressed: () => context
                        .read<MovementsBloc>()
                        .add(const MovementsStarted()),
                  ),
                ),
              );
          }
        },
        child: BlocBuilder<MovementsBloc, MovementsState>(
          builder: (context, state) {
            return switch (state) {
              MovementsInitial() || MovementsLoading() => const Center(
                  child: CircularProgressIndicator(),
                ),
              MovementsFailure(:final message, :final lastReadyState) =>
                lastReadyState != null
                    ? _buildContent(context, lastReadyState)
                    : _ErrorView(
                        message: message,
                        onRetry: () => context
                            .read<MovementsBloc>()
                            .add(const MovementsStarted()),
                      ),
              MovementsReady() => _buildContent(context, state),
            };
          },
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, MovementsReady state) {
    final theme = Theme.of(context);

    return BlocBuilder<PrivacyCubit, PrivacyState>(
      builder: (context, privacyState) {
        final summary = state.summary;
        final visibleMovements = state.visibleMovements;

        final authState = context.watch<AuthBloc?>()?.state;
        final greetingName = switch (authState) {
          AuthAuthenticated(:final user) => user.displayName?.isNotEmpty == true
              ? user.displayName!
              : user.email.split('@').first,
          _ => 'estudiante UNSAAC',
        };

        return RefreshIndicator(
          onRefresh: () async {
            context.read<MovementsBloc>().add(const MovementsStarted());
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(
                'Hola, $greetingName',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Gestión de movimientos y flujo BLoC en tiempo real.',
                style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              // Tarjeta de balance con soporte de privacidad
              BalanceCard(
                summary: summary,
                hideBalance: privacyState.hideBalance,
                onTogglePrivacy: () =>
                    context.read<PrivacyCubit>().togglePrivacy(),
              ),
              const SizedBox(height: 16),

              // Tarjeta de clima desacoplada vía API REST (Sesión 07)
              if (context.read<WeatherBloc?>() != null) ...[
                const WeatherCard(),
                const SizedBox(height: 16),
              ],

              // Reto 2: Indicador de guardado visible sin destruir la lista
              if (state.isSaving) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    'Guardando cambios en la billetera...',
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Botones de acción rápida para agregar ingresos o egresos
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => _showAddDialog(
                        context,
                        type: MovementType.income,
                      ),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Ingreso'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showAddDialog(
                        context,
                        type: MovementType.expense,
                      ),
                      icon: const Icon(Icons.remove_rounded),
                      label: const Text('Egreso'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Encabezado de la lista con acción para vaciar
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Historial de movimientos',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: summary.isEmpty ? null : () => _confirmClear(context),
                    icon: const Icon(Icons.clear_all_rounded, size: 18),
                    label: const Text('Vaciar'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Reto 2 (Sesión 06): Búsqueda interactiva en tiempo real
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Buscar por concepto o categoría...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: state.searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _searchController.clear();
                            context
                                .read<MovementsBloc>()
                                .add(const MovementsSearchChanged(''));
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.35),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (query) {
                  context
                      .read<MovementsBloc>()
                      .add(MovementsSearchChanged(query));
                },
              ),
              const SizedBox(height: 12),

              // Reto 4: Filtro de presentación con BlocSelector
              BlocSelector<MovementsBloc, MovementsState, MovementFilter>(
                selector: (currentState) => switch (currentState) {
                  MovementsReady(:final filter) => filter,
                  MovementsFailure(:final lastReadyState)
                      when lastReadyState != null =>
                    lastReadyState.filter,
                  _ => MovementFilter.all,
                },
                builder: (context, activeFilter) {
                  return SegmentedButton<MovementFilter>(
                    segments: const [
                      ButtonSegment(
                        value: MovementFilter.all,
                        label: Text('Todos'),
                        icon: Icon(Icons.list_alt_rounded, size: 16),
                      ),
                      ButtonSegment(
                        value: MovementFilter.income,
                        label: Text('Ingresos'),
                        icon: Icon(Icons.south_west_rounded, size: 16),
                      ),
                      ButtonSegment(
                        value: MovementFilter.expense,
                        label: Text('Egresos'),
                        icon: Icon(Icons.north_east_rounded, size: 16),
                      ),
                    ],
                    selected: {activeFilter},
                    onSelectionChanged: (newSelection) {
                      context
                          .read<MovementsBloc>()
                          .add(MovementsFilterChanged(newSelection.first));
                    },
                  );
                },
              ),
              const SizedBox(height: 14),

              // Renderizado reactivo con ListView.builder y ValueKey (Sesión 06)
              if (visibleMovements.isEmpty)
                _EmptyMovements(
                  filter: state.filter,
                  searchQuery: state.searchQuery,
                  onAdd: state.searchQuery.trim().isEmpty
                      ? () => _showAddDialog(
                            context,
                            type: state.filter == MovementFilter.income
                                ? MovementType.income
                                : MovementType.expense,
                          )
                      : null,
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: visibleMovements.length,
                  itemBuilder: (context, index) {
                    final movement = visibleMovements[index];
                    return MovementTile(
                      key: ValueKey(movement.id),
                      movement: movement,
                      hideAmount: privacyState.hideBalance,
                      onTap: () {
                        try {
                          context.pushNamed(
                            AppRoutes.movementDetailName,
                            pathParameters: {'id': movement.id},
                          );
                        } catch (_) {}
                      },
                      onEdit: () => _showEditDialog(context, movement),
                      onDelete: () => _confirmDelete(context, movement.id),
                    );
                  },
                ),

              const SizedBox(height: 16),
              FirebaseStatusCard(status: widget.firebaseStatus),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  'Sesión 08 · Panel de indicadores y gráficas con fl_chart (Cierre D4)',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        );
      },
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
              'Ocurrió un error al cargar la información.',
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
  const _EmptyMovements({
    this.filter = MovementFilter.all,
    this.searchQuery = '',
    this.onAdd,
  });

  final MovementFilter filter;
  final String searchQuery;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final label = searchQuery.trim().isNotEmpty
        ? 'No se encontraron movimientos para "$searchQuery".'
        : switch (filter) {
            MovementFilter.income => 'No hay ingresos registrados.',
            MovementFilter.expense => 'No hay egresos registrados.',
            MovementFilter.all => 'Todavía no registraste movimientos.',
          };

    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              searchQuery.trim().isNotEmpty
                  ? Icons.search_off_rounded
                  : Icons.receipt_long_outlined,
              size: 40,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            if (onAdd != null) ...[
              const SizedBox(height: 14),
              FilledButton.tonalIcon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Registrar movimiento'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
