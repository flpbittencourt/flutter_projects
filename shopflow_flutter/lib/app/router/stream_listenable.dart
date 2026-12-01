import 'dart:async';

import 'package:flutter/foundation.dart';

/// Adapta um [Stream] para [Listenable], para o `refreshListenable` do
/// go_router: a cada evento, os `redirect` são reavaliados.
final class StreamListenable extends ChangeNotifier {
  StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
