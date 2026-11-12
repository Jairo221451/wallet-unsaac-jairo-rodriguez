import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_state.dart';

/// `Cubit` que controla la visibilidad de los saldos e importes.
///
/// Permite al usuario ocultar montos cuando se encuentra en lugares públicos
/// manteniendo la integridad de los datos en memoria.
class PrivacyCubit extends Cubit<PrivacyState> {
  PrivacyCubit({bool initialHideBalance = false})
    : super(PrivacyState(hideBalance: initialHideBalance));

  void togglePrivacy() {
    emit(state.copyWith(hideBalance: !state.hideBalance));
  }

  void setPrivacy(bool hide) {
    emit(state.copyWith(hideBalance: hide));
  }
}
