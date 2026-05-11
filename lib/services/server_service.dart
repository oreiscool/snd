import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;

class ServerService {
  HttpServer? server;
  bool _isRunning = false;
  bool get isRunning => _isRunning;

  Future<void> startServer() async {
    Response handler(Request request) {
      return Response.ok('I love you!');
    }

    server = await io.serve(handler, '0.0.0.0', 8080);
    debugPrint(
      'Server running on localhost:${server!.address.host}:${server!.port}',
    );
    _isRunning = true;
  }

  Future<void> stopServer() async {
    _isRunning = false;
    await server?.close();
    debugPrint('Server stopped');
  }
}
