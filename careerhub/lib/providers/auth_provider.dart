import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_notifier.dart';

/// Indirection provider so the data layer (auth_interceptor.dart) never has
/// to import auth_notifier.dart directly, which would create a circular
/// import between the data layer and the providers layer.
final onUnauthenticatedProvider = Provider<void Function()>((ref) {
  return () {
    ref.invalidate(authProvider);
  };
});

/// Bridges Riverpod's AuthNotifier state into a ChangeNotifier so it can be
/// used as the `refreshListenable` for a GoRouter (or similar) instance.
class AuthStateListenable extends ChangeNotifier {
  AuthStateListenable(Ref ref) {
    _subscription = ref.listen(
      authProvider,
      (previous, next) {
        notifyListeners();
      },
    );
  }

  late final ProviderSubscription _subscription;

  @override
  void dispose() {
    _subscription.close();
    super.dispose();
  }
}

final authStateListenableProvider = Provider<AuthStateListenable>((ref) {
  final listenable = AuthStateListenable(ref);
  ref.onDispose(listenable.dispose);
  return listenable;
});