import 'dart:convert';
import 'dart:io';

import '../core/app_constants.dart';
import '../models/device_switch_state.dart';

class TcpDeviceService {
  Future<bool> ping(String? ip) async {
    if (ip == null || ip.isEmpty) return false;

    Socket? socket;
    try {
      socket = await Socket.connect(
        ip,
        AppConstants.commandPort,
        timeout: AppConstants.pingTimeout,
      );
      return true;
    } catch (_) {
      return false;
    } finally {
      socket?.destroy();
    }
  }

  Future<void> sendCommand({
    required String ip,
    required String command,
  }) async {
    Socket? socket;
    try {
      socket = await Socket.connect(
        ip,
        AppConstants.commandPort,
        timeout: AppConstants.socketTimeout,
      );
      socket.write(command);
      await socket.flush();
    } finally {
      socket?.destroy();
    }
  }

  Future<DeviceSwitchState?> fetchStatus(String ip) async {
    Socket? socket;
    try {
      socket = await Socket.connect(
        ip,
        AppConstants.statusPort,
        timeout: AppConstants.pingTimeout,
      );

      final List<String> lines = await socket
          .timeout(const Duration(seconds: 3))
          .cast<List<int>>()
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .take(4)
          .toList()
          .timeout(const Duration(seconds: 3), onTimeout: () => <String>[]);

      if (lines.isEmpty) return null;
      return DeviceSwitchState.fromGpioLines(lines);
    } catch (_) {
      return null;
    } finally {
      socket?.destroy();
    }
  }
}
