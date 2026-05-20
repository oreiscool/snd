import 'dart:async';
import 'package:bonsoir/bonsoir.dart';
import 'package:flutter/material.dart';
import 'package:snd/models/device.dart';
import '../services/network_service.dart';

class DiscoveryService {
  BonsoirBroadcast? _broadcast;
  BonsoirDiscovery? _discovery;
  final deviceNotifier = ValueNotifier<List<Device>>([]);

  Future<void> startBroadcast() async {
    var deviceName = await NetworkService().getDeviceName();
    final service = BonsoirService(
      name: deviceName ?? 'Unknown Device',
      type: '_snd._tcp',
      port: 8080,
    );
    _broadcast = BonsoirBroadcast(service: service);
    await _broadcast!.initialize();
    await _broadcast!.start();
  }

  Future<void> stopBroadcast() async {
    await _broadcast?.stop();
    _broadcast = null;
  }

  Future<void> startDiscovery() async {
    _discovery = BonsoirDiscovery(type: '_snd._tcp');

    await _discovery!.initialize();

    _findDevices();

    await _discovery!.start();
  }

  void _findDevices() {
    _discovery!.eventStream!.listen((event) {
      switch (event) {
        case BonsoirDiscoveryServiceFoundEvent():
          debugPrint('Service found : ${event.service.toJson()}');
          event.service.resolve(_discovery!.serviceResolver);
          break;
        case BonsoirDiscoveryServiceResolvedEvent():
          debugPrint('Service resolved : ${event.service.toJson()}');
          deviceNotifier.value = [
            ...deviceNotifier.value,
            Device(
              name: event.service.name,
              ipAddress: event.service.host,
              port: event.service.port,
            ),
          ];
          break;
        case BonsoirDiscoveryServiceUpdatedEvent():
          debugPrint('Service updated : ${event.service.toJson()}');
          break;
        case BonsoirDiscoveryServiceLostEvent():
          debugPrint('Service lost : ${event.service.toJson()}');
          deviceNotifier.value = deviceNotifier.value
              .where((d) => d.name != event.service.name)
              .toList();
          break;
        default:
          debugPrint('Another event occurred : $event.');
          break;
      }
    });
  }

  Future<void> stopDiscovery() async {
    await _discovery?.stop();
    _discovery = null;
  }
}
