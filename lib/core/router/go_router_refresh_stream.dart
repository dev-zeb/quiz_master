import 'dart:async';

import 'package:flutter/foundation.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  final Stream<dynamic> stream;

  GoRouterRefreshStream(this.stream) {
    _subscription = stream.listen(
      (_) => notifyListeners(),
      onError: (_, _) {
        // Authentication errors should be represented by AuthState.
        notifyListeners();
      },
    );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
