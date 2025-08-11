
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'home_screen.dart';
import 'ReconProvider.dart'; // Add this import

void main() {
  runApp(const ReconApp());
}

class ReconApp extends StatelessWidget {
  const ReconApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ReconProvider(),
      child: MaterialApp(
        title: 'Reconciliation App',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: const HomeScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}