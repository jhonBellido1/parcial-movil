import 'package:app_parcial/auth/auth_validators.dart';
import 'package:app_parcial/router/app_router.dart';
import 'package:app_parcial/screens/video_feed_page.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthValidators', () {
    test('requires a value', () {
      expect(AuthValidators.required('  ', 'El nombre'), isNotNull);
      expect(AuthValidators.required('Ana', 'El nombre'), isNull);
    });

    test('validates email format', () {
      expect(AuthValidators.email(''), isNotNull);
      expect(AuthValidators.email('correo-invalido'), isNotNull);
      expect(AuthValidators.email('ana@example.com'), isNull);
    });

    test('requires passwords with at least six characters', () {
      expect(AuthValidators.password('12345'), isNotNull);
      expect(AuthValidators.password('123456'), isNull);
    });

    test('requires matching confirmation password', () {
      expect(AuthValidators.confirmPassword('', 'secret1'), isNotNull);
      expect(AuthValidators.confirmPassword('different', 'secret1'), isNotNull);
      expect(AuthValidators.confirmPassword('secret1', 'secret1'), isNull);
    });
  });

  group('authRedirect', () {
    test('allows unauthenticated users only on login and registration', () {
      expect(authRedirect(isAuthenticated: false, location: '/login'), isNull);
      expect(
        authRedirect(isAuthenticated: false, location: '/registro'),
        isNull,
      );
      expect(authRedirect(isAuthenticated: false, location: '/feed'), '/login');
    });

    test('sends authenticated users to the feed', () {
      expect(authRedirect(isAuthenticated: true, location: '/feed'), isNull);
      expect(authRedirect(isAuthenticated: true, location: '/login'), '/feed');
      expect(
        authRedirect(isAuthenticated: true, location: '/registro'),
        '/feed',
      );
    });
  });

  test('the demo feed contains four different videos', () {
    expect(demoVideoPosts, hasLength(4));
    expect(demoVideoPosts.map((post) => post.videoUrl).toSet(), hasLength(4));
  });
}
