import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../core/app_constants.dart';

class OtaUploadResult {
  const OtaUploadResult({required this.success, required this.message});

  final bool success;
  final String message;
}

class OtaService {
  Future<OtaUploadResult> uploadFirmware({
    required String ip,
    required File firmwareFile,
    required void Function(int percent) onProgress,
  }) async {
    if (!await firmwareFile.exists()) {
      return const OtaUploadResult(
        success: false,
        message: 'Firmware file not found.',
      );
    }

    final int totalBytes = await firmwareFile.length();
    if (totalBytes <= 0) {
      return const OtaUploadResult(
        success: false,
        message: 'Selected firmware file is empty.',
      );
    }

    RawSocket? socket;
    try {
      socket = await RawSocket.connect(
        ip,
        AppConstants.otaPort,
        timeout: AppConstants.socketTimeout,
      );

      int sentBytes = 0;
      await for (final List<int> chunk in firmwareFile.openRead()) {
        await _writeAll(socket, chunk);
        sentBytes += chunk.length;
        final int percent = ((sentBytes * 100) / totalBytes)
            .clamp(0, 100)
            .round();
        onProgress(percent);
      }

      socket.shutdown(SocketDirection.send);

      String response = '';
      try {
        response = await _readSingleLine(
          socket,
        ).timeout(const Duration(seconds: 15));
      } on TimeoutException {
        return const OtaUploadResult(
          success: false,
          message: 'No response from device after upload.',
        );
      }

      if (response.trim() == 'OTA_OK') {
        onProgress(100);
        return const OtaUploadResult(success: true, message: 'OTA Success!');
      }

      return OtaUploadResult(
        success: false,
        message:
            'OTA Failed: ${response.trim().isEmpty ? "Unknown response" : response.trim()}',
      );
    } catch (e) {
      return OtaUploadResult(success: false, message: 'OTA Error: $e');
    } finally {
      socket?.close();
    }
  }

  Future<void> _writeAll(RawSocket socket, List<int> data) async {
    int offset = 0;
    while (offset < data.length) {
      final int written = socket.write(data, offset, data.length - offset);
      if (written <= 0) {
        await Future<void>.delayed(const Duration(milliseconds: 1));
        continue;
      }
      offset += written;
    }
  }

  Future<String> _readSingleLine(RawSocket socket) async {
    final Completer<String> completer = Completer<String>();
    final StringBuffer buffer = StringBuffer();

    late final StreamSubscription<RawSocketEvent> sub;
    sub = socket.listen(
      (RawSocketEvent event) {
        if (event == RawSocketEvent.read) {
          final List<int>? bytes = socket.read();
          if (bytes == null || bytes.isEmpty) return;
          buffer.write(utf8.decode(bytes, allowMalformed: true));
          final String all = buffer.toString();
          final int lineBreak = all.indexOf('\n');
          if (lineBreak >= 0 && !completer.isCompleted) {
            completer.complete(all.substring(0, lineBreak).trim());
          }
        } else if (event == RawSocketEvent.readClosed ||
            event == RawSocketEvent.closed) {
          if (!completer.isCompleted) {
            completer.complete(buffer.toString().trim());
          }
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!completer.isCompleted) {
          completer.completeError(error, stackTrace);
        }
      },
      cancelOnError: true,
    );

    return completer.future.whenComplete(() async {
      await sub.cancel();
    });
  }
}
