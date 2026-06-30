import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'settings_panel.dart';
import 'open_device_settings_method_channel.dart';

/// The interface that implementations of open_device_settings must implement.
abstract class DeviceSettingsPlatform extends PlatformInterface {
  DeviceSettingsPlatform() : super(token: _token);

  static final Object _token = Object();

  static DeviceSettingsPlatform _instance = MethodChannelOpenSettingsPanel();

  static DeviceSettingsPlatform get instance => _instance;

  static set instance(DeviceSettingsPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// Opens the given [panel] on the current platform.
  /// Returns `true` if the panel was opened successfully.
  Future<bool> openSettings(
    SettingsPanel panel, {
    String? packageName,
  }) {
    throw UnimplementedError('openSettings() has not been implemented.');
  }

  /// Returns `true` if [panel] is supported on the current platform.
  Future<bool> isSupported(SettingsPanel panel) {
    throw UnimplementedError('isSupported() has not been implemented.');
  }

  /// Opens the system settings at the top level.
  Future<bool> openSystemSettings() {
    throw UnimplementedError('openSystemSettings() has not been implemented.');
  }
}