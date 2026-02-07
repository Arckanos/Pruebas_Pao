import 'package:flutter/material.dart';
import 'ui/screens/group_list_screen.dart';

void main() {
  runApp(const FairShareApp());
}

class FairShareApp extends StatelessWidget {
  const FairShareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FairShare - Gastos entre amigos',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      home: const GroupListScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
