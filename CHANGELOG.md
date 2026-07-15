## 1.0.1
- Remove PrivacyInfo file in macOS for remove the warning in build.

## 1.0.0

- Initial release.
- Added support for opening native system settings panels on Android,
  iOS, Windows, macOS, and Linux.
- Added `DeviceSettings.open(...)`, `DeviceSettings.isSupported(...)`,
  and `DeviceSettings.openSystemSettings()` APIs.
- Added `DeviceSettings.getSupportedPanels()` to list available panels on
  the current platform.
- Included broad `SettingsPanel` enum support for network, display,
  notifications, apps, security, privacy, system, and hardware settings.
