import 'package:flutter/material.dart';
import 'package:snd/services/server_service.dart';
import 'package:snd/services/transfer_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ServerService _serverService = ServerService();
  final TransferService _transferService = TransferService();

  Widget _pickFileButton() {
    return ElevatedButton(
      onPressed: () async {
        // await _transferService.pickAndSendFile();
      },
      child: const Text('Pick File'),
    );
  }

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
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [_startButton(), _pickFileButton()],
        ),
      ),
    );
  }
}
