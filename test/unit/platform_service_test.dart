import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channelName = 'perpustakaan_mini/native';
  const MethodChannel channel = MethodChannel(channelName);

  group('Unit Test 3 - PlatformChannel Method Calls', () {
    final List<MethodCall> log = [];

    setUp(() {
      log.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        log.add(methodCall);
        switch (methodCall.method) {
          case 'getBatteryLevel':
            return 88;
          case 'vibrate':
            return true;
          default:
            return null;
        }
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('getBatteryLevel mengembalikan persentase baterai dari native',
        () async {
      final int? level = await channel.invokeMethod<int>('getBatteryLevel');

      expect(level, 88);
      expect(log.length, 1);
      expect(log.first.method, 'getBatteryLevel');
    });

    test('vibrate mengirim argumen duration dan mengembalikan true', () async {
      final bool? result = await channel.invokeMethod<bool>(
        'vibrate',
        {'duration': 150},
      );

      expect(result, isTrue);
      expect(log.length, 1);
      expect(log.first.method, 'vibrate');
      expect(log.first.arguments, {'duration': 150});
    });
  });
}
