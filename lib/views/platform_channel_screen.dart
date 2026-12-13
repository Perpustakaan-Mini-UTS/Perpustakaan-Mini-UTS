import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/platform_service.dart';

class PlatformChannelScreen extends StatefulWidget {
  const PlatformChannelScreen({super.key});

  @override
  State<PlatformChannelScreen> createState() => _PlatformChannelScreenState();
}

class _PlatformChannelScreenState extends State<PlatformChannelScreen> {
  final PlatformService _platformService = PlatformService();

  String _batteryLevel = 'Belum Diketahui';
  String _vibrateStatus = 'Siap diuji';
  bool _isLoadingBattery = false;
  bool _isVibrating = false;

  Future<void> _getBatteryLevel() async {
    setState(() => _isLoadingBattery = true);
    String batteryStatus = 'Level baterai tidak tersedia di perangkat ini.';
    try {
      final int? result = await _platformService.getBatteryLevel();
      if (result != null) {
        batteryStatus = 'Level Baterai saat ini: $result%';
      }
    } on PlatformException catch (e) {
      batteryStatus =
          "Gagal mengambil level baterai: '${e.message ?? e.code}'.";
    } catch (e) {
      batteryStatus = 'Terjadi kesalahan saat membaca baterai: $e';
    } finally {
      if (mounted) {
        setState(() {
          _batteryLevel = batteryStatus;
          _isLoadingBattery = false;
        });
      }
    }
  }

  Future<void> _triggerVibrate() async {
    setState(() => _isVibrating = true);
    String status = 'Getar tidak didukung di perangkat ini.';
    try {
      final bool ok = await _platformService.vibrate(durationMs: 150);
      if (ok) {
        status = 'Perangkat bergetar.';
      }
    } on PlatformException catch (e) {
      status = "Gagal memicu getar: '${e.message ?? e.code}'.";
    } catch (e) {
      status = 'Terjadi kesalahan saat memicu getar: $e';
    } finally {
      if (mounted) {
        setState(() {
          _vibrateStatus = status;
          _isVibrating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fitur Native (Platform Channel)'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Icon(
                      Icons.battery_charging_full,
                      size: 48,
                      color: Colors.green,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _batteryLevel,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _isLoadingBattery ? null : _getBatteryLevel,
                      icon: const Icon(Icons.refresh),
                      label: Text(
                        _isLoadingBattery ? 'Memuat...' : 'Cek Level Baterai',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Icon(
                      Icons.vibration,
                      size: 48,
                      color: Colors.indigo,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _vibrateStatus,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _isVibrating ? null : _triggerVibrate,
                      icon: const Icon(Icons.vibration),
                      label: Text(
                        _isVibrating
                            ? 'Menggetarkan...'
                            : 'Uji Getar Perangkat',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
