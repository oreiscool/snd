import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart' as srf;

class ServerService {
  HttpServer? server;
  bool _isRunning = false;
  bool get isRunning => _isRunning;
  var router = srf.Router();

  Response _handleRequest(Request request) {
    return Response.ok('Request received!');
  }

  Response _handleUpload(Request request) {
    return Response.ok('Upload received!');
  }

  Response _test(Request request) {
    return Response.ok('I love you!');
  }

  ServerService() {
    router.post('/request', _handleRequest);
    router.post('/upload', _handleUpload);
    router.get('/', _test);
  }

  Future<void> startServer() async {
    server = await io.serve(router.call, '0.0.0.0', 8080);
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
