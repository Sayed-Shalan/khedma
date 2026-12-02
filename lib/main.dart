import 'package:flutter/material.dart';

void main() {
  runApp(const KhedmaApp());
}

/// Placeholder shell. The Arabic-first catalog lands in the first feature
/// PR; see docs/adr for the plan.
class KhedmaApp extends StatelessWidget {
  const KhedmaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Khedma',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00695C)),
        useMaterial3: true,
      ),
      home: const Scaffold(body: Center(child: Text('Khedma'))),
    );
  }
}
