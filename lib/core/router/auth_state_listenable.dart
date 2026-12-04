import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../features/auth/domain/entities/app_user.dart';

/// Turns the auth-state stream into the [Listenable] go_router needs for
/// `refreshListenable`, and remembers whether someone is signed in.
class AuthStateListenable extends ChangeNotifier {
  AuthStateListenable(Stream<AppUser?> authState, {AppUser? initialUser})
    : _isSignedIn = initialUser != null {
    _subscription = authState.listen(
      (user) => _update(isSignedIn: user != null),
      // A broken auth stream is treated as signed out.
      onError: (Object _) => _update(isSignedIn: false),
    );
  }

  late final StreamSubscription<AppUser?> _subscription;
  bool _isSignedIn;

  bool get isSignedIn => _isSignedIn;

  void _update({required bool isSignedIn}) {
    if (isSignedIn == _isSignedIn) return;
    _isSignedIn = isSignedIn;
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
