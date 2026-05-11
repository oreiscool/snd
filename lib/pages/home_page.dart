import 'package:flutter/material.dart';
import 'package:snd/services/server_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ServerService _serverService = ServerService();

  Widget _startButton() {
    return ElevatedButton(
      onPressed: () {
        _serverService.isRunning
            ? _serverService.stopServer()
            : _serverService.startServer();
        setState(() {});
      },

      child: Text(_serverService.isRunning ? 'Stop Server' : 'Start Server'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: _startButton()));
  }
}
