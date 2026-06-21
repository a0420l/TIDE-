import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'screens/auth_gate.dart';
import 'theme/tide_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // App Check is what lets the Flutter client call Gemini through Firebase AI
  // Logic WITHOUT a raw API key in the app — it proves requests come from your
  // genuine, unmodified app. Debug providers are fine while developing; switch
  // to Play Integrity / App Attest / reCAPTCHA for release builds.
  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.debug,
    appleProvider: AppleProvider.debug,
  );

  runApp(const TideApp());
}

class TideApp extends StatelessWidget {
  const TideApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tide',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: TideColors.accent,
        scaffoldBackgroundColor: TideColors.background,
      ),
      home: const AuthGate(),
    );
  }
}
