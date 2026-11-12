import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/balance_card.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/movement_tile.dart';

void main() {
  final testSummary = WalletSummary(
    movements: [
      Movement(
        id: '1',
        title: 'Beca universitaria',
        category: 'Educación',
        amount: 800.0,
        type: MovementType.income,
        date: DateTime(2026, 11, 1),
      ),
      Movement(
        id: '2',
        title: 'Almuerzo comedor',
        category: 'Alimentación',
        amount: 15.5,
        type: MovementType.expense,
        date: DateTime(2026, 11, 2),
      ),
    ],
  );

  group('BalanceCard Privacy', () {
    testWidgets('muestra importes exactos cuando hideBalance es false', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BalanceCard(
              summary: testSummary,
              hideBalance: false,
            ),
          ),
        ),
      );

      expect(find.text('S/ 784.50'), findsOneWidget);
      expect(find.text('S/ 800.00'), findsOneWidget);
      expect(find.text('S/ 15.50'), findsOneWidget);
      expect(find.byTooltip('Ocultar saldo'), findsOneWidget);
    });

    testWidgets('enmascara importes cuando hideBalance es true', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BalanceCard(
              summary: testSummary,
              hideBalance: true,
            ),
          ),
        ),
      );

      expect(find.text('S/ ••••••'), findsOneWidget);
      expect(find.text('S/ •••'), findsNWidgets(2));
      expect(find.byTooltip('Mostrar saldo'), findsOneWidget);
    });

    testWidgets('al presionar el botón de ojo se dispara onTogglePrivacy', (
      tester,
    ) async {
      var invoked = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BalanceCard(
              summary: testSummary,
              hideBalance: false,
              onTogglePrivacy: () => invoked = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byTooltip('Ocultar saldo'));
      await tester.pump();

      expect(invoked, isTrue);
    });
  });

  group('MovementTile Privacy', () {
    final movement = Movement(
      id: '1',
      title: 'Beca universitaria',
      category: 'Educación',
      amount: 800.0,
      type: MovementType.income,
      date: DateTime(2026, 11, 1),
    );

    testWidgets('muestra importe exacto cuando hideAmount es false', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MovementTile(
              movement: movement,
              hideAmount: false,
            ),
          ),
        ),
      );

      expect(find.text('+ S/ 800.00'), findsOneWidget);
    });

    testWidgets('muestra importe enmascarado cuando hideAmount es true', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MovementTile(
              movement: movement,
              hideAmount: true,
            ),
          ),
        ),
      );

      expect(find.text('+ S/ •••'), findsOneWidget);
      expect(find.text('+ S/ 800.00'), findsNothing);
    });
  });
}
