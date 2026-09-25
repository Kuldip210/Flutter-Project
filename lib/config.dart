import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Config {
  static String? _customHost;

  // Your PC's active Wi-Fi LAN IP (verified working on port 6070):
  static const String pcWifiIp = '10.91.221.117';
  static const String emulatorIp = '10.0.2.2';
  static const String pcHotspotIp = '192.168.137.1';
  static const String defaultPort = '6070';

  static void setCustomHost(String host) {
    String h = host.trim();
    if (h.isNotEmpty) {
      if (!h.startsWith('http://') && !h.startsWith('https://')) {
        h = 'http://$h';
      }
      // Check if port is missing
      final uri = Uri.tryParse(h);
      if (uri != null && uri.port == 0) {
        h = '$h:$defaultPort';
      }
      _customHost = h;
    }
  }

  static Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('custom_server_host');
      if (saved != null && saved.isNotEmpty) {
        _customHost = saved;
      }
    } catch (_) {}
  }

  static Future<void> saveHost(String host) async {
    setCustomHost(host);
    final prefs = await SharedPreferences.getInstance();
    if (_customHost != null) {
      await prefs.setString('custom_server_host', _customHost!);
    }
  }

  static String get hostUrl {
    if (_customHost != null && _customHost!.isNotEmpty) {
      return _customHost!;
    }
    if (kIsWeb) {
      return 'http://127.0.0.1:$defaultPort';
    }
    if (Platform.isAndroid) {
      // By default on Android, connect directly to PC LAN IP so physical phone AND emulator both work!
      return 'http://$pcWifiIp:$defaultPort';
    }
    return 'http://127.0.0.1:$defaultPort';
  }

  static String get baseUrl => '$hostUrl/api';
  static const String agmarknetAPIKey = 'AGMARKNET_API_KEY';
}