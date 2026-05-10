import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Widget _startButton() {
    return ElevatedButton(onPressed: () {}, child: const Text("Start"));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: _startButton()));
  }
}
