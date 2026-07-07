import 'package:flutter/material.dart';

import 'views/redacteur_interface.dart';

/// Couleur rose/magenta principale de l'application (voir maquette du PDF).
const Color kRoseMagenta = Color(0xFFE6007E);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MonApplication());
}

class MonApplication extends StatelessWidget {
  const MonApplication({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestion des redacteurs',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: kRoseMagenta,
          primary: kRoseMagenta,
        ),
        useMaterial3: true,
      ),
      home: const RedacteurInterface(),
    );
  }
}
