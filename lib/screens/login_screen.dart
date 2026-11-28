import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../auth/auth_service.dart';
import '../auth/auth_validators.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSubmitting = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;

    await _runSignIn(() async {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    });
  }

  Future<void> _signInWithGoogle() {
    return _runSignIn(() async {
      await AuthService.signInWithGoogle();
    });
  }

  Future<void> _signInWithFacebook() {
    return _runSignIn(() async {
      await AuthService.signInWithFacebook();
    });
  }

  Future<void> _runSignIn(Future<void> Function() signIn) async {
    if (_isSubmitting) return;

    setState(() => _isSubmitting = true);
    try {
      await signIn();
    } on FirebaseAuthException catch (error) {
      if (mounted) _showError(_loginErrorMessage(error.code));
    } on GoogleSignInException catch (error) {
      if (error.code != GoogleSignInExceptionCode.canceled && mounted) {
        _showError('No se pudo iniciar sesión con Google. Revisa su configuración.');
      }
    } on PlatformException catch (error) {
      if (mounted) _showError(_platformErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  String _loginErrorMessage(String code) {
    return switch (code) {
      'invalid-credential' || 'wrong-password' || 'user-not-found' =>
        'El correo o la contraseña son incorrectos.',
      'account-exists-with-different-credential' =>
        'Ya existe una cuenta con este correo usando otro método de inicio.',
      'operation-not-allowed' =>
        'Este método de inicio de sesión no está habilitado en Firebase.',
      'facebook-not-configured' =>
        'Configura el App ID de Facebook para habilitar este método.',
      'missing-google-id-token' =>
        'Google no devolvió un token. Revisa la configuración OAuth de Firebase.',
      'google-sign-in-unavailable' =>
        'Google Sign-In no está disponible en esta plataforma.',
      'invalid-email' => 'El correo electrónico no es válido.',
      'user-disabled' => 'Esta cuenta está deshabilitada.',
      'too-many-requests' =>
        'Hubo demasiados intentos. Espera un momento e inténtalo otra vez.',
      'network-request-failed' =>
        'No hay conexión. Revisa tu internet e inténtalo de nuevo.',
      _ => 'No se pudo iniciar sesión. Inténtalo de nuevo.',
    };
  }

  String _platformErrorMessage(PlatformException error) {
    if (error.code.toLowerCase().contains('cancel')) {
      return 'Se canceló el inicio de sesión.';
    }
    return 'No se pudo iniciar sesión con el proveedor seleccionado. '
        'Verifica la configuración de Google o Facebook.';
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.play_circle_fill_rounded,
                    size: 64,
                    color: Color(0xFF1565C0),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Bienvenido',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Inicia sesión para continuar',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 28),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _emailController,
                              decoration: const InputDecoration(
                                labelText: 'Correo electrónico',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email],
                              validator: AuthValidators.email,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _passwordController,
                              decoration: InputDecoration(
                                labelText: 'Contraseña',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  tooltip: _obscurePassword
                                      ? 'Mostrar contraseña'
                                      : 'Ocultar contraseña',
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              validator: (value) =>
                                  AuthValidators.required(value, 'La contraseña'),
                              onFieldSubmitted: (_) => _signIn(),
                            ),
                            const SizedBox(height: 24),
                            FilledButton(
                              onPressed: _isSubmitting ? null : _signIn,
                              child: _isSubmitting
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Iniciar sesión'),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                                  onPressed: _isSubmitting
                                      ? null
                                      : _signInWithGoogle,
                                  icon: const Icon(Icons.g_mobiledata, size: 28),
                                  label: const Text('Iniciar sesión con Google'),
                            ),
                            const SizedBox(height: 8),
                            OutlinedButton.icon(
                                  onPressed: _isSubmitting
                                      ? null
                                      : _signInWithFacebook,
                                  icon: const Icon(Icons.facebook),
                                  label: const Text('Iniciar sesión con Facebook'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () => context.go('/registro'),
                    child: const Text('¿No tienes cuenta? Regístrate'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
