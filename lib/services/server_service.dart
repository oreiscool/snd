import 'dart:io';
import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart' as srf;
import 'package:shelf_multipart/shelf_multipart.dart';
import 'package:file_save_directory/file_save_directory.dart';

class ServerService {
  HttpServer? server;
  bool _isRunning = false;
  bool get isRunning => _isRunning;
  var router = srf.Router();
  Completer<bool>? _transferCompleter;

  Future<Response> _handleRequest(Request request) async {
    _transferCompleter = Completer<bool>();
    final body = await request.readAsString();
    final data = jsonDecode(body);
    debugPrint(data['name']);
    debugPrint(data['size'].toString());
    debugPrint(data['device']);
    final accepted = await _transferCompleter!.future;
    return accepted
        ? Response.ok('Request accepted, ready for upload!')
        : Response.forbidden('Request denied by user.');
  }

  Future<Response> _handleUpload(Request request) async {
    if (request.multipart() case var multipart?) {
      await for (final part in multipart.parts) {
        final headers = part.headers;
        final bytes = await part.readBytes();
        debugPrint(headers['content-disposition']);
        final filename = headers['content-disposition']
            ?.split('filename=')[1]
            .replaceAll('"', '');
        await FileSaveDirectory.instance.saveFile(
          fileName: filename!,
          fileBytes: bytes,
          location: SaveLocation.downloads,
        );
        debugPrint('Saved to: ${SaveLocation.downloads}/$filename');
      }
    }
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

  void respondToRequest(bool accepted) {
    _transferCompleter?.complete(accepted);
  }
}
