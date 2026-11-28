import 'dart:async';
import 'package:flutter/foundation.dart';

/// Adaptador que convierte un Stream reactivo (como AuthBloc.stream) en un
/// Listenable que GoRouter pueda escuchar mediante refreshListenable.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
          (dynamic _) => notifyListeners(),
        );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
