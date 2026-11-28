import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../firebase_options.dart';

class AuthService {
  AuthService._();

  static const facebookAppId = String.fromEnvironment('FACEBOOK_APP_ID');
  static const _facebookGraphVersion = 'v18.0';

  static Future<void>? _googleInitialization;
  static Future<void>? _facebookWebInitialization;

  static Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      return FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider());
    }
    if (!_supportsNativeGoogleSignIn) {
      throw FirebaseAuthException(
        code: 'google-sign-in-unavailable',
        message: 'Google Sign-In no está disponible en esta plataforma.',
      );
    }

    await _initializeGoogleSignIn();
    if (!GoogleSignIn.instance.supportsAuthenticate()) {
      throw FirebaseAuthException(
        code: 'google-sign-in-unavailable',
        message: 'Google Sign-In no está disponible en esta plataforma.',
      );
    }

    final googleUser = await GoogleSignIn.instance.authenticate();
    final idToken = googleUser.authentication.idToken;
    if (idToken == null) {
      throw FirebaseAuthException(
        code: 'missing-google-id-token',
        message: 'Google no devolvió un token de autenticación.',
      );
    }

    return FirebaseAuth.instance.signInWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );
  }

  static Future<UserCredential?> signInWithFacebook() async {
    if (_usesFacebookWebSdk) {
      await _initializeFacebookForWeb();
    }

    final result = await FacebookAuth.instance.login(
      permissions: const ['email', 'public_profile'],
    );
    if (result.status == LoginStatus.cancelled) return null;

    final accessToken = result.accessToken;
    if (result.status != LoginStatus.success || accessToken == null) {
      throw FirebaseAuthException(
        code: 'facebook-login-failed',
        message:
            result.message ?? 'Facebook no pudo completar el inicio de sesión.',
      );
    }

    final OAuthCredential credential;
    if (accessToken is LimitedToken) {
      credential = OAuthProvider('facebook.com').credential(
        idToken: accessToken.tokenString,
        rawNonce: accessToken.nonce,
      );
    } else {
      credential = FacebookAuthProvider.credential(accessToken.tokenString);
    }

    return FirebaseAuth.instance.signInWithCredential(credential);
  }

  static Future<List<String>> signOut() async {
    await FirebaseAuth.instance.signOut();
    final failedProviders = <String>[];

    if (_supportsNativeGoogleSignIn) {
      try {
        await _initializeGoogleSignIn();
        await GoogleSignIn.instance.signOut();
      } on GoogleSignInException catch (_) {
        failedProviders.add('Google');
      } on PlatformException catch (_) {
        failedProviders.add('Google');
      }
    }

    if (!_usesFacebookWebSdk || facebookAppId.isNotEmpty) {
      try {
        if (_usesFacebookWebSdk) await _initializeFacebookForWeb();
        await FacebookAuth.instance.logOut();
      } on PlatformException catch (_) {
        failedProviders.add('Facebook');
      }
    }

    return failedProviders;
  }

  static Future<void> _initializeGoogleSignIn() {
    return _googleInitialization ??= GoogleSignIn.instance.initialize(
      clientId: switch (defaultTargetPlatform) {
        TargetPlatform.iOS => DefaultFirebaseOptions.ios.iosClientId,
        TargetPlatform.macOS => DefaultFirebaseOptions.macos.iosClientId,
        _ => null,
      },
    );
  }

  static bool get _supportsNativeGoogleSignIn =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  static bool get _usesFacebookWebSdk =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.windows;

  static Future<void> _initializeFacebookForWeb() {
    if (facebookAppId.isEmpty) {
      throw FirebaseAuthException(
        code: 'facebook-not-configured',
        message: 'Configura FACEBOOK_APP_ID para habilitar Facebook en la web.',
      );
    }

    return _facebookWebInitialization ??= FacebookAuth.instance
        .webAndDesktopInitialize(
          appId: facebookAppId,
          cookie: true,
          xfbml: true,
          version: _facebookGraphVersion,
        );
  }
}
