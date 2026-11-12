import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_state.dart';

void main() {
  group('PrivacyCubit', () {
    test('inicia con los saldos visibles (hideBalance: false)', () {
      expect(PrivacyCubit().state.hideBalance, isFalse);
    });

    test('acepta un valor inicial explícito', () {
      expect(
        PrivacyCubit(initialHideBalance: true).state.hideBalance,
        isTrue,
      );
    });

    blocTest<PrivacyCubit, PrivacyState>(
      'togglePrivacy alterna de visible a oculto y viceversa',
      build: PrivacyCubit.new,
      act: (cubit) {
        cubit.togglePrivacy();
        cubit.togglePrivacy();
      },
      expect: () => const [
        PrivacyState(hideBalance: true),
        PrivacyState(hideBalance: false),
      ],
    );

    blocTest<PrivacyCubit, PrivacyState>(
      'setPrivacy emite el estado solicitado',
      build: PrivacyCubit.new,
      act: (cubit) => cubit.setPrivacy(true),
      expect: () => const [PrivacyState(hideBalance: true)],
    );
  });
}
