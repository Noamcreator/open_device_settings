/// Represents all available system settings panels that can be opened.
///
/// Not all settings are available on every platform.
/// Use [OpenSettingsPanel.canOpen] to check availability.
enum SettingsPanel {
  // ─── Network ───────────────────────────────────────────────────────────────
  /// Open WiFi / wireless network settings
  wifi,

  /// Open Ethernet / wired network settings
  ethernet,

  /// Open Bluetooth settings
  bluetooth,

  /// Open NFC settings (Android only)
  nfc,

  /// Open mobile/cellular data settings (Android & iOS)
  mobileData,

  /// Open hotspot / tethering settings (Android)
  hotspot,

  /// Open VPN settings
  vpn,

  /// Open airplane mode settings
  airplaneMode,

  /// Open network & internet settings (general)
  network,

  /// Open data usage settings (Android)
  dataUsage,

  /// Open DNS settings
  dns,

  // ─── Display & Appearance ──────────────────────────────────────────────────
  /// Open display / screen settings
  display,

  /// Open brightness settings
  brightness,

  /// Open night mode / blue light filter settings
  nightMode,

  /// Open wallpaper settings
  wallpaper,

  /// Open screen resolution settings
  screenResolution,

  /// Open screen timeout settings
  screenTimeout,

  /// Open font size settings
  fontSize,

  /// Open text size & display settings
  textSize,

  /// Open dark mode settings
  darkMode,

  /// Open accessibility display settings
  colorCorrection,

  // ─── Sound & Notifications ─────────────────────────────────────────────────
  /// Open sound / audio settings
  sound,

  /// Open volume settings
  volume,

  /// Open notification settings
  notification,

  /// Open do not disturb / focus settings
  doNotDisturb,

  /// Open ringtone settings
  ringtone,

  /// Open alarm settings
  alarms,

  /// Open accessibility sound settings
  captionSettings,

  // ─── Apps & Storage ────────────────────────────────────────────────────────
  /// Open application / apps settings
  apps,

  /// Open storage / disk usage settings
  storage,

  /// Open default apps settings
  defaultApps,

  /// Open app permissions settings
  appPermissions,

  /// Open app notifications settings (per-app)
  appNotifications,

  // ─── Security & Privacy ────────────────────────────────────────────────────
  /// Open security settings
  security,

  /// Open privacy settings
  privacy,

  /// Open location / GPS settings
  location,

  /// Open screen lock / PIN / biometrics settings
  screenLock,

  /// Open fingerprint settings
  fingerprint,

  /// Open face recognition settings
  faceRecognition,

  /// Open two-factor authentication settings
  twoFactorAuth,

  /// Open encryption settings
  encryption,

  /// Open permissions manager
  permissions,

  /// Open trusted credentials settings
  trustedCredentials,

  /// Open camera & microphone permissions
  cameraMicrophone,

  // ─── Battery & Power ───────────────────────────────────────────────────────
  /// Open battery settings
  battery,

  /// Open power saver / low power mode settings
  powerSaver,

  /// Open battery usage stats
  batteryUsage,

  /// Open sleep settings
  sleep,

  /// Open power management settings
  powerManagement,

  // ─── Accounts & Sync ───────────────────────────────────────────────────────
  /// Open accounts settings
  accounts,

  /// Open sync settings
  sync,

  /// Open cloud / backup settings
  cloudBackup,

  /// Open Google account settings (Android)
  googleAccount,

  /// Open Apple ID / iCloud settings (iOS/macOS)
  appleAccount,

  // ─── System & General ──────────────────────────────────────────────────────
  /// Open general / about device settings
  about,

  /// Open system settings (top-level)
  system,

  /// Open language & input settings
  language,

  /// Open keyboard settings
  keyboard,

  /// Open date & time settings
  dateTime,

  /// Open region & format settings
  region,

  /// Open accessibility settings
  accessibility,

  /// Open developer options (Android)
  developerOptions,

  /// Open software update / system update settings
  softwareUpdate,

  /// Open reset / factory reset settings
  reset,

  /// Open backup settings
  backup,

  /// Open search settings
  search,

  // ─── Hardware & Sensors ────────────────────────────────────────────────────
  /// Open camera settings
  camera,

  /// Open microphone settings
  microphone,

  /// Open printer settings
  printer,

  /// Open Bluetooth device management
  bluetoothDevices,

  /// Open USB settings (Android)
  usb,

  /// Open touchpad settings (Desktop)
  touchpad,

  /// Open mouse settings (Desktop)
  mouse,

  /// Open keyboard shortcuts (Desktop)
  keyboardShortcuts,

  /// Open display/monitor arrangement (Desktop)
  multipleDisplays,

  // ─── Parental Controls ─────────────────────────────────────────────────────
  /// Open parental controls / screen time settings
  parentalControls,

  /// Open screen time settings (iOS/macOS)
  screenTime,

  // ─── Specialized ───────────────────────────────────────────────────────────
  /// Open app-specific notification channel settings (Android only)
  appNotificationChannel,

  /// Open ignore battery optimization settings (Android)
  ignoreBatteryOptimization,

  /// Open write system settings permission (Android)
  writeSystemSettings,

  /// Open manage all files access (Android)
  manageAllFiles,

  /// Open install unknown apps settings (Android)
  installUnknownApps,

  /// Open usage access settings (Android)
  usageAccess,

  /// Open notification listener settings (Android)
  notificationListenerSettings,

  /// Open overlay / draw over other apps permission (Android)
  overlayPermission,
}

/// Extension providing metadata about each settings panel.
extension SettingsPanelExtension on SettingsPanel {
  /// Human-readable label for this setting.
  String get label {
    switch (this) {
      case SettingsPanel.wifi: return 'WiFi';
      case SettingsPanel.ethernet: return 'Ethernet';
      case SettingsPanel.bluetooth: return 'Bluetooth';
      case SettingsPanel.nfc: return 'NFC';
      case SettingsPanel.mobileData: return 'Mobile Data';
      case SettingsPanel.hotspot: return 'Hotspot & Tethering';
      case SettingsPanel.vpn: return 'VPN';
      case SettingsPanel.airplaneMode: return 'Airplane Mode';
      case SettingsPanel.network: return 'Network & Internet';
      case SettingsPanel.dataUsage: return 'Data Usage';
      case SettingsPanel.dns: return 'DNS';
      case SettingsPanel.display: return 'Display';
      case SettingsPanel.brightness: return 'Brightness';
      case SettingsPanel.nightMode: return 'Night Mode';
      case SettingsPanel.wallpaper: return 'Wallpaper';
      case SettingsPanel.screenResolution: return 'Screen Resolution';
      case SettingsPanel.screenTimeout: return 'Screen Timeout';
      case SettingsPanel.fontSize: return 'Font Size';
      case SettingsPanel.textSize: return 'Text Size';
      case SettingsPanel.darkMode: return 'Dark Mode';
      case SettingsPanel.colorCorrection: return 'Color Correction';
      case SettingsPanel.sound: return 'Sound';
      case SettingsPanel.volume: return 'Volume';
      case SettingsPanel.notification: return 'Notifications';
      case SettingsPanel.doNotDisturb: return 'Do Not Disturb';
      case SettingsPanel.ringtone: return 'Ringtone';
      case SettingsPanel.alarms: return 'Alarms';
      case SettingsPanel.captionSettings: return 'Caption Settings';
      case SettingsPanel.apps: return 'Applications';
      case SettingsPanel.storage: return 'Storage';
      case SettingsPanel.defaultApps: return 'Default Apps';
      case SettingsPanel.appPermissions: return 'App Permissions';
      case SettingsPanel.appNotifications: return 'App Notifications';
      case SettingsPanel.security: return 'Security';
      case SettingsPanel.privacy: return 'Privacy';
      case SettingsPanel.location: return 'Location';
      case SettingsPanel.screenLock: return 'Screen Lock';
      case SettingsPanel.fingerprint: return 'Fingerprint';
      case SettingsPanel.faceRecognition: return 'Face Recognition';
      case SettingsPanel.twoFactorAuth: return 'Two-Factor Auth';
      case SettingsPanel.encryption: return 'Encryption';
      case SettingsPanel.permissions: return 'Permissions';
      case SettingsPanel.trustedCredentials: return 'Trusted Credentials';
      case SettingsPanel.cameraMicrophone: return 'Camera & Microphone';
      case SettingsPanel.battery: return 'Battery';
      case SettingsPanel.powerSaver: return 'Power Saver';
      case SettingsPanel.batteryUsage: return 'Battery Usage';
      case SettingsPanel.sleep: return 'Sleep';
      case SettingsPanel.powerManagement: return 'Power Management';
      case SettingsPanel.accounts: return 'Accounts';
      case SettingsPanel.sync: return 'Sync';
      case SettingsPanel.cloudBackup: return 'Cloud & Backup';
      case SettingsPanel.googleAccount: return 'Google Account';
      case SettingsPanel.appleAccount: return 'Apple ID & iCloud';
      case SettingsPanel.about: return 'About Device';
      case SettingsPanel.system: return 'System Settings';
      case SettingsPanel.language: return 'Language & Input';
      case SettingsPanel.keyboard: return 'Keyboard';
      case SettingsPanel.dateTime: return 'Date & Time';
      case SettingsPanel.region: return 'Region & Format';
      case SettingsPanel.accessibility: return 'Accessibility';
      case SettingsPanel.developerOptions: return 'Developer Options';
      case SettingsPanel.softwareUpdate: return 'Software Update';
      case SettingsPanel.reset: return 'Reset';
      case SettingsPanel.backup: return 'Backup';
      case SettingsPanel.search: return 'Search';
      case SettingsPanel.camera: return 'Camera';
      case SettingsPanel.microphone: return 'Microphone';
      case SettingsPanel.printer: return 'Printers';
      case SettingsPanel.bluetoothDevices: return 'Bluetooth Devices';
      case SettingsPanel.usb: return 'USB';
      case SettingsPanel.touchpad: return 'Touchpad';
      case SettingsPanel.mouse: return 'Mouse';
      case SettingsPanel.keyboardShortcuts: return 'Keyboard Shortcuts';
      case SettingsPanel.multipleDisplays: return 'Multiple Displays';
      case SettingsPanel.parentalControls: return 'Parental Controls';
      case SettingsPanel.screenTime: return 'Screen Time';
      case SettingsPanel.appNotificationChannel: return 'App Notification Channel';
      case SettingsPanel.ignoreBatteryOptimization: return 'Battery Optimization';
      case SettingsPanel.writeSystemSettings: return 'Write System Settings';
      case SettingsPanel.manageAllFiles: return 'Manage All Files';
      case SettingsPanel.installUnknownApps: return 'Install Unknown Apps';
      case SettingsPanel.usageAccess: return 'Usage Access';
      case SettingsPanel.notificationListenerSettings: return 'Notification Listener';
      case SettingsPanel.overlayPermission: return 'Draw Over Other Apps';
    }
  }

  /// Category for grouping in UI.
  String get category {
    switch (this) {
      case SettingsPanel.wifi:
      case SettingsPanel.ethernet:
      case SettingsPanel.bluetooth:
      case SettingsPanel.nfc:
      case SettingsPanel.mobileData:
      case SettingsPanel.hotspot:
      case SettingsPanel.vpn:
      case SettingsPanel.airplaneMode:
      case SettingsPanel.network:
      case SettingsPanel.dataUsage:
      case SettingsPanel.dns:
        return 'Network';
      case SettingsPanel.display:
      case SettingsPanel.brightness:
      case SettingsPanel.nightMode:
      case SettingsPanel.wallpaper:
      case SettingsPanel.screenResolution:
      case SettingsPanel.screenTimeout:
      case SettingsPanel.fontSize:
      case SettingsPanel.textSize:
      case SettingsPanel.darkMode:
      case SettingsPanel.colorCorrection:
        return 'Display';
      case SettingsPanel.sound:
      case SettingsPanel.volume:
      case SettingsPanel.notification:
      case SettingsPanel.doNotDisturb:
      case SettingsPanel.ringtone:
      case SettingsPanel.alarms:
      case SettingsPanel.captionSettings:
        return 'Sound';
      case SettingsPanel.apps:
      case SettingsPanel.storage:
      case SettingsPanel.defaultApps:
      case SettingsPanel.appPermissions:
      case SettingsPanel.appNotifications:
        return 'Apps';
      case SettingsPanel.security:
      case SettingsPanel.privacy:
      case SettingsPanel.location:
      case SettingsPanel.screenLock:
      case SettingsPanel.fingerprint:
      case SettingsPanel.faceRecognition:
      case SettingsPanel.twoFactorAuth:
      case SettingsPanel.encryption:
      case SettingsPanel.permissions:
      case SettingsPanel.trustedCredentials:
      case SettingsPanel.cameraMicrophone:
        return 'Security & Privacy';
      case SettingsPanel.battery:
      case SettingsPanel.powerSaver:
      case SettingsPanel.batteryUsage:
      case SettingsPanel.sleep:
      case SettingsPanel.powerManagement:
        return 'Battery & Power';
      case SettingsPanel.accounts:
      case SettingsPanel.sync:
      case SettingsPanel.cloudBackup:
      case SettingsPanel.googleAccount:
      case SettingsPanel.appleAccount:
        return 'Accounts';
      case SettingsPanel.camera:
      case SettingsPanel.microphone:
      case SettingsPanel.printer:
      case SettingsPanel.bluetoothDevices:
      case SettingsPanel.usb:
      case SettingsPanel.touchpad:
      case SettingsPanel.mouse:
      case SettingsPanel.keyboardShortcuts:
      case SettingsPanel.multipleDisplays:
        return 'Hardware';
      case SettingsPanel.parentalControls:
      case SettingsPanel.screenTime:
        return 'Family';
      default:
        return 'System';
    }
  }
}