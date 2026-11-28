import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app_messenger.dart';
import 'firebase_options.dart';
import 'router/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const AppParcial());
}

class AppParcial extends StatelessWidget {
  const AppParcial({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'app_parcial',
      scaffoldMessengerKey: appScaffoldMessengerKey,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0),
        ),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      routerConfig: appRouter,
    );
  }
}
