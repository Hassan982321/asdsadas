import 'package:flutter/services.dart';

class LauncherBridge {
  static const _channel = MethodChannel('ios_launcher/native');
  static Future<List<Map<String, dynamic>>> getApps() async {
    final result = await _channel.invokeMethod<List<dynamic>>('getApps') ?? [];
    return result.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }
  static Future<bool> launchApp(String packageName) async =>
      await _channel.invokeMethod<bool>('launchApp', {'packageName': packageName}) ?? false;
  static Future<void> requestDefaultHome() => _channel.invokeMethod('requestDefaultHome');
  static Future<void> openHomeSettings() => _channel.invokeMethod('openHomeSettings');
  static Future<void> openNotificationAccess() => _channel.invokeMethod('openNotificationAccess');
  static Future<void> openUsageAccess() => _channel.invokeMethod('openUsageAccess');
  static Future<void> openWifiSettings() => _channel.invokeMethod('openWifiSettings');
  static Future<void> openBluetoothSettings() => _channel.invokeMethod('openBluetoothSettings');
  static Future<void> openSystemSettings() => _channel.invokeMethod('openSystemSettings');
  static Future<void> openRotationSettings() => _channel.invokeMethod('openRotationSettings');
  static Future<void> openAppDetails() => _channel.invokeMethod('openAppDetails');
}
