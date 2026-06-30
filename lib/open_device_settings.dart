import 'settings_panel.dart';
import 'open_device_settings_platform_interface.dart';

/// {@template open_device_settings}
/// **DeviceSettings** — Open any system settings screen across all platforms.
///
/// Supports Android, iOS, Windows, macOS, and Linux with a unified API.
///
/// ## Quick start
///
/// ```dart
/// // Open WiFi settings
/// await DeviceSettings.open(SettingsPanel.wifi);
///
/// // Open Bluetooth settings
/// await DeviceSettings.open(SettingsPanel.bluetooth);
///
/// // Check if a setting is available on the current platform
/// final supported = await DeviceSettings.isSupported(SettingsPanel.nfc);
/// ```
/// {@endtemplate}
class DeviceSettings {
  DeviceSettings._();

  static DeviceSettingsPlatform get _platform =>
      DeviceSettingsPlatform.instance;

  /// Opens the specified [panel] settings screen.
  ///
  /// Returns `true` if the settings screen was successfully launched.
  /// Returns `false` if the settings is not available or an error occurred.
  ///
  /// Optional [packageName] is used on Android to open app-specific settings
  /// (e.g., for [SettingsPanel.appNotifications] or [SettingsPanel.appPermissions]).
  ///
  /// Example:
  /// ```dart
  /// final opened = await DeviceSettings.open(SettingsPanel.wifi);
  /// if (!opened) {
  ///   print('Could not open WiFi settings');
  /// }
  /// ```
  static Future<bool> open(
    SettingsPanel panel, {
    String? packageName,
  }) {
    return _platform.openSettings(panel, packageName: packageName);
  }

  /// Checks whether [panel] is supported on the current platform.
  ///
  /// Example:
  /// ```dart
  /// if (await DeviceSettings.isSupported(SettingsPanel.nfc)) {
  ///   await DeviceSettings.open(SettingsPanel.nfc);
  /// }
  /// ```
  static Future<bool> isSupported(SettingsPanel panel) {
    return _platform.isSupported(panel);
  }

  /// Opens the top-level system settings screen.
  ///
  /// This is the most broadly supported option across all platforms.
  static Future<bool> openSystemSettings() {
    return _platform.openSystemSettings();
  }

  /// Returns all [SettingsPanel] values that are supported on the current platform.
  ///
  /// This can be used to build a dynamic UI showing only available settings.
  static Future<List<SettingsPanel>> getSupportedPanels() async {
    final panels = SettingsPanel.values;
    final results = await Future.wait(
      panels.map((p) => _platform.isSupported(p)),
    );
    return [
      for (int i = 0; i < panels.length; i++)
        if (results[i]) panels[i],
    ];
  }
}