import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perpustakaan_mini/views/platform_channel_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel('perpustakaan_mini/native');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
      if (call.method == 'getBatteryLevel') {
        return 92;
      }
      if (call.method == 'vibrate') {
        return true;
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  testWidgets(
      'Widget Test - PlatformChannelScreen menampilkan status awal dan memperbarui level baterai',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PlatformChannelScreen(),
      ),
    );

    // Verifikasi tampilan awal
    expect(find.text('Fitur Native (Platform Channel)'), findsOneWidget);
    expect(find.text('Belum Diketahui'), findsOneWidget);
    expect(find.text('Cek Level Baterai'), findsOneWidget);
    expect(find.text('Uji Getar Perangkat'), findsOneWidget);

    // Tekan tombol cek level baterai
    await tester.tap(find.text('Cek Level Baterai'));
    await tester.pumpAndSettle();

    // Verifikasi hasil tampil di layar
    expect(find.text('Level Baterai saat ini: 92%'), findsOneWidget);
  });
}
