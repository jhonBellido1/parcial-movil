import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../screens/feed_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';

String? authRedirect({
  required bool isAuthenticated,
  required String location,
}) {
  if (isAuthenticated) {
    return location == '/feed' ? null : '/feed';
  }

  return location == '/login' || location == '/registro' ? null : '/login';
}

class AuthStateRefresh extends ChangeNotifier {
  AuthStateRefresh(Stream<User?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<User?> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}

final _authStateRefresh = AuthStateRefresh(
  FirebaseAuth.instance.authStateChanges(),
);

final GoRouter appRouter = GoRouter(
  initialLocation: '/login',
  refreshListenable: _authStateRefresh,
  redirect: (context, state) => authRedirect(
    isAuthenticated: FirebaseAuth.instance.currentUser != null,
    location: state.matchedLocation,
  ),
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/registro',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/feed',
      builder: (context, state) => const FeedScreen(),
    ),
  ],
);
