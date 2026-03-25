import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import '../core/app_constants.dart';

class BleProvisioningService {
  final Guid _serviceUuid = Guid(AppConstants.bleServiceUuid);
  final Guid _ssidUuid = Guid(AppConstants.bleSsidUuid);
  final Guid _passUuid = Guid(AppConstants.blePassUuid);
  final Guid _ipUuid = Guid(AppConstants.bleIpUuid);

  Future<String> provisionDevice({
    required String targetMac,
    required String ssid,
    required String password,
    required void Function(String message) onStatus,
  }) async {
    await _ensurePermissions();

    final BluetoothAdapterState state =
        await FlutterBluePlus.adapterState.first;
    if (state != BluetoothAdapterState.on) {
      throw Exception(
        'Bluetooth is turned off. Please enable Bluetooth and try again.',
      );
    }

    final BluetoothDevice device = await _scanForDevice(targetMac, onStatus);
    onStatus('Connecting to $targetMac...');

    await device.connect(
      license: License.free,
      timeout: const Duration(seconds: 20),
    );

    try {
      final List<BluetoothService> services = await device.discoverServices();
      final BluetoothService service = _findService(services, _serviceUuid);
      final BluetoothCharacteristic ssidChar = _findCharacteristic(
        service,
        _ssidUuid,
      );
      final BluetoothCharacteristic passChar = _findCharacteristic(
        service,
        _passUuid,
      );
      final BluetoothCharacteristic? ipChar = _tryFindCharacteristic(
        service,
        _ipUuid,
      );

      final Completer<String> ipCompleter = Completer<String>();
      StreamSubscription<List<int>>? ipSub;

      if (ipChar != null) {
        ipSub = ipChar.onValueReceived.listen((List<int> value) {
          final String ip = utf8.decode(value, allowMalformed: true).trim();
          if (ip.isNotEmpty && !ipCompleter.isCompleted) {
            ipCompleter.complete(ip);
          }
        });
        await ipChar.setNotifyValue(true);

        try {
          final List<int> existingValue = await ipChar.read();
          final String existingIp = utf8
              .decode(existingValue, allowMalformed: true)
              .trim();
          if (existingIp.isNotEmpty && !ipCompleter.isCompleted) {
            ipCompleter.complete(existingIp);
          }
        } catch (_) {}
      }

      onStatus('Sending Wi-Fi credentials...');
      await ssidChar.write(utf8.encode(ssid), withoutResponse: false);
      await passChar.write(utf8.encode(password), withoutResponse: false);
      onStatus('Credentials sent. Waiting for IP...');

      String ip = '';
      if (ipChar != null) {
        ip = await ipCompleter.future.timeout(
          const Duration(seconds: 25),
          onTimeout: () => '',
        );
        await ipSub?.cancel();
      }

      if (ip.isEmpty) {
        onStatus('Credentials sent. IP notification not received.');
      } else {
        onStatus('IP received: $ip');
      }
      return ip;
    } finally {
      if (device.isConnected) {
        await device.disconnect(queue: false);
      }
    }
  }

  Future<BluetoothDevice> _scanForDevice(
    String macAddress,
    void Function(String message) onStatus,
  ) async {
    final String target = macAddress.toUpperCase();
    final Completer<BluetoothDevice> completer = Completer<BluetoothDevice>();

    late final StreamSubscription<List<ScanResult>> sub;
    sub = FlutterBluePlus.scanResults.listen((List<ScanResult> results) {
      for (final ScanResult result in results) {
        if (result.device.remoteId.str.toUpperCase() == target &&
            !completer.isCompleted) {
          completer.complete(result.device);
          break;
        }
      }
    });

    onStatus('Scanning for $target...');
    try {
      await FlutterBluePlus.startScan(
        withRemoteIds: <String>[target],
        timeout: const Duration(seconds: 10),
      );
      return await completer.future.timeout(
        const Duration(seconds: 12),
        onTimeout: () =>
            throw TimeoutException('Unable to find device $target'),
      );
    } finally {
      await FlutterBluePlus.stopScan();
      await sub.cancel();
    }
  }

  Future<void> _ensurePermissions() async {
    if (!Platform.isAndroid) return;

    final Map<Permission, PermissionStatus> statuses = await <Permission>[
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ].request();

    final bool denied = statuses.values.any(
      (PermissionStatus status) =>
          status.isDenied || status.isPermanentlyDenied || status.isRestricted,
    );

    if (denied) {
      throw Exception(
        'Bluetooth and location permissions are required for provisioning.',
      );
    }
  }

  BluetoothService _findService(List<BluetoothService> services, Guid uuid) {
    for (final BluetoothService service in services) {
      if (service.uuid == uuid) return service;
    }
    throw Exception('Provisioning BLE service not found.');
  }

  BluetoothCharacteristic _findCharacteristic(
    BluetoothService service,
    Guid uuid,
  ) {
    for (final BluetoothCharacteristic characteristic
        in service.characteristics) {
      if (characteristic.uuid == uuid) return characteristic;
    }
    throw Exception('Required BLE characteristic not found: $uuid');
  }

  BluetoothCharacteristic? _tryFindCharacteristic(
    BluetoothService service,
    Guid uuid,
  ) {
    for (final BluetoothCharacteristic characteristic
        in service.characteristics) {
      if (characteristic.uuid == uuid) return characteristic;
    }
    return null;
  }
}
