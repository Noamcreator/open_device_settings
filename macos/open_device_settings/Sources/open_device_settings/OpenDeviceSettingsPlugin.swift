import Cocoa
import FlutterMacOS

public class OpenDeviceSettingsPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "open_device_settings", binaryMessenger: registrar.messenger)
    let instance = OpenDeviceSettingsPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "openSettings":
      guard let args = call.arguments as? [String: Any],
            let panelName = args["panel"] as? String else {
        result(FlutterError(code: "INVALID_ARGUMENT", message: "panel is required", details: nil))
        return
      }
      let packageName = args["packageName"] as? String
      result(openSettings(panelName: panelName, packageName: packageName))

    case "isSupported":
      guard let args = call.arguments as? [String: Any],
            let panelName = args["panel"] as? String else {
        result(FlutterError(code: "INVALID_ARGUMENT", message: "panel is required", details: nil))
        return
      }
      result(isSupported(panelName: panelName))

    case "openSystemSettings":
      result(openSystemSettings())

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func isSupported(panelName: String) -> Bool {
    switch panelName {
    case "wifi", "ethernet", "mobileData", "vpn", "airplaneMode", "network", 
         "bluetooth", "bluetoothDevices", "display", "brightness", "wallpaper", 
         "nightMode", "darkMode", "textSize", "fontSize", "screenTimeout", 
         "colorCorrection", "sound", "volume", "notification", "doNotDisturb", 
         "ringtone", "alarms", "captionSettings", "apps", "storage", "defaultApps", 
         "appPermissions", "appNotifications", "security", "privacy", "location", 
         "screenLock", "fingerprint", "faceRecognition", "twoFactorAuth", "encryption", 
         "permissions", "trustedCredentials", "cameraMicrophone", "camera", "microphone", 
         "battery", "powerSaver", "batteryUsage", "sleep", "powerManagement", "accounts", 
         "sync", "cloudBackup", "appleAccount", "about", "system", "language", "languageInput", 
         "keyboard", "dateTime", "region", "accessibility", "softwareUpdate", "reset", 
         "backup", "search", "parentalControls", "screenTime", "printer", "touchpad", 
         "mouse", "keyboardShortcuts", "multipleDisplays", "focus", "fileVault", "sharing":
      return true

    case "nfc", "hotspot", "dataUsage", "googleAccount", "developerOptions", "usb", 
         "ignoreBatteryOptimization", "writeSystemSettings", "manageAllFiles", "installUnknownApps", 
         "usageAccess", "notificationListenerSettings", "overlayPermission", "appNotificationChannel":
      return false

    default:
      return false
    }
  }

  private func openSettings(panelName: String, packageName: String?) -> Bool {
    let urlString: String?

    switch panelName {
    // --- RÉSEAU (SÉPARÉ) ---
    case "wifi":
      urlString = "x-apple.systempreferences:com.apple.wifi-settings-extension"
    case "ethernet":
      urlString = "x-apple.systempreferences:com.apple.Network-Settings.extension?Ethernet"
    case "mobileData", "network", "airplaneMode":
      urlString = "x-apple.systempreferences:com.apple.Network-Settings.extension"
    case "vpn":
      urlString = "x-apple.systempreferences:com.apple.NetworkExtensionSettingsUI.NESettingsUIExtension"
    case "bluetooth", "bluetoothDevices":
      urlString = "x-apple.systempreferences:com.apple.BluetoothSettings"

    // --- AFFICHAGE & APPARENCE ---
    case "display", "brightness", "screenTimeout", "multipleDisplays":
      urlString = "x-apple.systempreferences:com.apple.Displays-Settings.extension"
    case "wallpaper":
      urlString = "x-apple.systempreferences:com.apple.Wallpaper-Settings.extension"
    case "darkMode":
      urlString = "x-apple.systempreferences:com.apple.Appearance-Settings.extension"
    case "nightMode":
      urlString = "x-apple.systempreferences:com.apple.Displays-Settings.extension?Night_Shift"

    // --- ACCESSIBILITÉ ---
    case "accessibility":
      urlString = "x-apple.systempreferences:com.apple.Accessibility-Settings.extension"
    case "textSize", "fontSize", "colorCorrection":
      urlString = "x-apple.systempreferences:com.apple.preference.universalaccess?Seeing_Display"
    case "captionSettings":
      urlString = "x-apple.systempreferences:com.apple.preference.universalaccess?Captions"

    // --- SON, NOTIFICATIONS & FOCUS ---
    case "sound", "volume", "ringtone", "alarms":
      urlString = "x-apple.systempreferences:com.apple.Sound-Settings.extension"
    case "notification":
      urlString = "x-apple.systempreferences:com.apple.Notifications-Settings.extension"
    case "doNotDisturb", "focus":
      urlString = "x-apple.systempreferences:com.apple.Focus-Settings.extension"
    case "screenTime":
      urlString = "x-apple.systempreferences:com.apple.Screen-Time-Settings.extension"

    // --- SÉCURITÉ & CONFIDENTIALITÉ ---
    case "security", "privacy", "permissions", "trustedCredentials", "cameraMicrophone":
      urlString = "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension"
    case "location":
      urlString = "x-apple.systempreferences:com.apple.preference.security?Privacy_LocationServices"
    case "camera":
      urlString = "x-apple.systempreferences:com.apple.preference.security?Privacy_Camera"
    case "microphone":
      urlString = "x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone"
    case "fileVault", "encryption":
      urlString = "x-apple.systempreferences:com.apple.preference.security?FileVault"
    case "screenLock", "fingerprint", "faceRecognition", "twoFactorAuth":
      urlString = "x-apple.systempreferences:com.apple.Lock-Screen-Settings.extension"

    // --- ÉNERGIE & BATTERIE ---
    case "battery", "powerSaver", "batteryUsage", "sleep", "powerManagement":
      urlString = "x-apple.systempreferences:com.apple.Battery-Settings.extension"

    // --- COMPTES ---
    case "accounts", "sync", "cloudBackup", "appleAccount":
      urlString = "x-apple.systempreferences:com.apple.systempreferences.AppleIDSettings"

    // --- SYSTÈME & GÉNÉRAL ---
    case "system", "apps", "appPermissions", "appNotifications", "defaultApps", "reset", "backup":
      urlString = "x-apple.systempreferences:com.apple.systempreferences.GeneralSettings"
    case "about":
      urlString = "x-apple.systempreferences:com.apple.SystemProfiler.AboutExtension"
    case "softwareUpdate":
      urlString = "x-apple.systempreferences:com.apple.Software-Update-Settings.extension"
    case "storage":
      urlString = "x-apple.systempreferences:com.apple.settings.Storage"
    case "language", "region":
      urlString = "x-apple.systempreferences:com.apple.Localization-Settings.extension"
    case "dateTime":
      urlString = "x-apple.systempreferences:com.apple.Date-Time-Settings.extension"
    case "sharing":
      urlString = "x-apple.systempreferences:com.apple.Sharing-Settings.extension"
    case "search":
      urlString = "x-apple.systempreferences:com.apple.Spotlight-Settings.extension"

    // --- MATÉRIEL & PÉRIPHÉRIQUES ---
    case "keyboard", "keyboardShortcuts", "languageInput":
      urlString = "x-apple.systempreferences:com.apple.Keyboard-Settings.extension"
    case "touchpad":
      urlString = "x-apple.systempreferences:com.apple.Trackpad-Settings.extension"
    case "mouse":
      urlString = "x-apple.systempreferences:com.apple.Mouse-Settings.extension"
    case "printer":
      urlString = "x-apple.systempreferences:com.apple.Print-Scan-Settings.extension"

    default:
      urlString = "x-apple.systempreferences:"
    }

    guard let str = urlString else { return false }
    return openURL(str)
  }

  private func openSystemSettings() -> Bool {
    return openURL("x-apple.systempreferences:")
  }

  @discardableResult
  private func openURL(_ urlString: String) -> Bool {
    guard let url = URL(string: urlString) else { return false }
    return NSWorkspace.shared.open(url)
  }
}