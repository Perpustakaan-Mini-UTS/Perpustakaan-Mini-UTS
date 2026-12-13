import 'package:flutter/services.dart';

class PlatformService {
  static const MethodChannel _channel =
      MethodChannel('perpustakaan_mini/native');

  Future<int?> getBatteryLevel() async {
    try {
      return await _channel.invokeMethod<int>('getBatteryLevel');
    } on PlatformException {
      return null;
    }
  }

  Future<bool> vibrate({int durationMs = 150}) async {
    try {
      final bool? ok = await _channel.invokeMethod<bool>(
        'vibrate',
        {'duration': durationMs},
      );
      return ok ?? false;
    } on PlatformException {
      return false;
    }
  }
}
