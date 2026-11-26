// lib/main.dart
import 'package:flutter/material.dart';

import 'telas/consulta_cep_screen.dart';

void main() => runApp(const ConsultaCepApp());

class ConsultaCepApp extends StatelessWidget {
  const ConsultaCepApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Consulta CEP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const ConsultaCepScreen(),
    );
  }
}
