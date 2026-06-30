import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'settings_panel.dart';
import 'open_device_settings_platform_interface.dart';

/// Method channel implementation of [DeviceSettingsPlatform].
class MethodChannelOpenSettingsPanel extends DeviceSettingsPlatform {
  @visibleForTesting
  final methodChannel = const MethodChannel('open_device_settings');

  @override
  Future<bool> openSettings(
    SettingsPanel panel, {
    String? packageName,
  }) async {
    try {
      final result = await methodChannel.invokeMethod<bool>(
        'openSettings',
        {
          'panel': panel.name,
          if (packageName != null) 'packageName': packageName,
        },
      );
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('[OpenSettingsPanel] Error opening ${panel.name}: ${e.message}');
      return false;
    }
  }

  @override
  Future<bool> isSupported(SettingsPanel panel) async {
    try {
      final result = await methodChannel.invokeMethod<bool>(
        'isSupported',
        {'panel': panel.name},
      );
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('[OpenSettingsPanel] Error checking support for ${panel.name}: ${e.message}');
      return false;
    }
  }

  @override
  Future<bool> openSystemSettings() async {
    try {
      final result = await methodChannel.invokeMethod<bool>('openSystemSettings');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('[OpenSettingsPanel] Error opening system settings: ${e.message}');
      return false;
    }
  }
}