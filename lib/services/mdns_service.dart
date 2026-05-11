import 'dart:async';
import 'package:multicast_dns/multicast_dns.dart';
import 'package:snd/models/device.dart';

class MdnsService {
  MDnsClient? _client;
  late StreamController<List<Device>> _deviceStreamController;
  bool _isRunning = false;

  Stream<List<Device>> get deviceStream => _deviceStreamController.stream;

  Future<void> startDiscovery() async {
    _deviceStreamController = StreamController<List<Device>>();
    _client = MDnsClient();
    await _client!.start();
    _isRunning = true;
    _discoveryLoop();
  }

  Future<void> stopDiscovery() async {
    _isRunning = false;
    _client!.stop();
    _deviceStreamController.close();
  }

  void _discoveryLoop() async {
    while (_isRunning) {
      final devices = await _findDevices();
      _deviceStreamController.add(devices);
      await Future.delayed(Duration(seconds: 2));
    }
  }

  Future<List<Device>> _findDevices() async {
    final List<Device> devices = [];
    const String name = '_snd._tcp.local';

    await for (final PtrResourceRecord ptr
        in _client!.lookup<PtrResourceRecord>(
          ResourceRecordQuery.serverPointer(name),
        )) {
      await for (final SrvResourceRecord srv
          in _client!.lookup<SrvResourceRecord>(
            ResourceRecordQuery.service(ptr.domainName),
          )) {
        devices.add(
          Device(
            name: ptr.domainName,
            ipAddress: srv.target,
            port: srv.port.toString(),
          ),
        );
      }
    }
    return devices;
  }
}
