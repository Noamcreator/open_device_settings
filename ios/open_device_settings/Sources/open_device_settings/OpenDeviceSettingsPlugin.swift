import Flutter
import UIKit

public class OpenDeviceSettingsPlugin: NSObject, FlutterPlugin {

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: "open_device_settings",
            binaryMessenger: registrar.messenger()
        )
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

    // MARK: - Supported check

    private func isSupported(panelName: String) -> Bool {
        switch panelName {
        // iOS supported
        case "wifi", "bluetooth", "mobileData", "vpn", "airplaneMode",
             "network", "notification", "doNotDisturb", "sound", "ringtone",
             "display", "brightness", "wallpaper", "darkMode", "textSize",
             "fontSize", "screenTime", "parentalControls",
             "privacy", "location", "security", "screenLock",
             "fingerprint", "faceRecognition", "camera", "microphone",
             "battery", "powerSaver", "about", "system",
             "language", "keyboard", "dateTime", "region",
             "accessibility", "softwareUpdate", "accounts",
             "cloudBackup", "appleAccount", "appPermissions",
             "appNotifications", "apps", "storage", "defaultApps":
            return true

        // iOS-unsupported
        case "nfc", "ethernet", "hotspot", "dataUsage",
             "googleAccount", "developerOptions", "usb",
             "ignoreBatteryOptimization", "writeSystemSettings",
             "manageAllFiles", "installUnknownApps",
             "usageAccess", "notificationListenerSettings",
             "overlayPermission", "appNotificationChannel",
             "touchpad", "mouse", "keyboardShortcuts",
             "multipleDisplays", "printer":
            return false

        default:
            return false
        }
    }

    // MARK: - Open settings

    // Fixed signature: added optional packageName parameter to match the method call
    private func openSettings(panelName: String, packageName: String? = nil) -> Bool {
        let urlString: String?

        switch panelName {
        // ─── Network ────────────────────────────────────────────────────────
        case "wifi":           urlString = "App-prefs:WIFI"
        case "bluetooth":      urlString = "App-prefs:Bluetooth"
        case "mobileData":     urlString = "App-prefs:MOBILE_DATA_SETTINGS_ID"
        case "vpn":            urlString = "App-prefs:General&path=VPN"
        case "airplaneMode":   urlString = "App-prefs:AIRPLANE_MODE"
        case "network":        urlString = "App-prefs:MOBILE_DATA_SETTINGS_ID"
        case "hotspot":        urlString = "App-prefs:INTERNET_TETHERING"
        case "dns":            urlString = "App-prefs:WIFI"

        // ─── Display ────────────────────────────────────────────────────────
        case "display":        urlString = "App-prefs:DISPLAY"
        case "brightness":     urlString = "App-prefs:DISPLAY"
        case "wallpaper":      urlString = "App-prefs:Wallpaper"
        case "nightMode":      urlString = "App-prefs:DISPLAY&path=NIGHT_SHIFT"
        case "darkMode":       urlString = "App-prefs:DISPLAY"
        case "textSize",
             "fontSize":       urlString = "App-prefs:ACCESSIBILITY&path=LARGER_TEXT"
        case "screenTimeout":  urlString = "App-prefs:General&path=AUTOLOCK"
        case "colorCorrection": urlString = "App-prefs:ACCESSIBILITY&path=DISPLAY_AND_TEXT_SIZE"

        // ─── Sound ──────────────────────────────────────────────────────────
        case "sound",
             "volume",
             "ringtone":       urlString = "App-prefs:Sounds"
        case "notification":   urlString = "App-prefs:NOTIFICATIONS_ID"
        case "doNotDisturb":   urlString = "App-prefs:DO_NOT_DISTURB"
        case "alarms":         urlString = "App-prefs:Sounds"

        // ─── Apps ───────────────────────────────────────────────────────────
        case "apps":           urlString = UIApplication.openSettingsURLString
        case "appNotifications",
             "appPermissions": urlString = UIApplication.openSettingsURLString
        case "defaultApps":    urlString = UIApplication.openSettingsURLString
        case "storage":        urlString = "App-prefs:General&path=iPhone%20Storage"

        // ─── Security & Privacy ─────────────────────────────────────────────
        case "security":       urlString = "App-prefs:General&path=Passcode"
        case "privacy":        urlString = "App-prefs:Privacy"
        case "location":       urlString = "App-prefs:Privacy&path=LOCATION"
        case "screenLock":     urlString = "App-prefs:General&path=Passcode"
        case "fingerprint",
             "faceRecognition": urlString = "App-prefs:General&path=Passcode"
        case "permissions":    urlString = "App-prefs:Privacy"
        case "cameraMicrophone": urlString = "App-prefs:Privacy&path=CAMERA"
        case "camera":         urlString = "App-prefs:Privacy&path=CAMERA"
        case "microphone":     urlString = "App-prefs:Privacy&path=MICROPHONE"

        // ─── Battery ────────────────────────────────────────────────────────
        case "battery",
             "powerSaver",
             "batteryUsage":   urlString = "App-prefs:BATTERY_USAGE"

        // ─── Accounts ───────────────────────────────────────────────────────
        case "accounts",
             "appleAccount":   urlString = "App-prefs:APPLE_ACCOUNT"
        case "cloudBackup":    urlString = "App-prefs:APPLE_ACCOUNT&path=iCloud"
        case "sync":           urlString = "App-prefs:APPLE_ACCOUNT"

        // ─── System ─────────────────────────────────────────────────────────
        case "about":          urlString = "App-prefs:General&path=About"
        case "system":         urlString = "App-prefs:"
        case "language":       urlString = "App-prefs:General&path=LANGUAGE"
        case "keyboard":       urlString = "App-prefs:General&path=Keyboard"
        case "dateTime":       urlString = "App-prefs:General&path=DATE_AND_TIME"
        case "region":         urlString = "App-prefs:General&path=LANGUAGE"
        case "accessibility":  urlString = "App-prefs:ACCESSIBILITY"
        case "softwareUpdate": urlString = "App-prefs:General&path=SOFTWARE_UPDATE_LINK"
        case "reset":          urlString = "App-prefs:General&path=RESET"
        case "backup":         urlString = "App-prefs:APPLE_ACCOUNT&path=iCloud"

        // ─── Family ─────────────────────────────────────────────────────────
        case "parentalControls",
             "screenTime":     urlString = "App-prefs:SCREEN_TIME"

        default:
            urlString = nil
        }

        guard let str = urlString else { return false }
        return openURL(str)
    }

    // Added missing implementation for openSystemSettings
    private func openSystemSettings() -> Bool {
        return openURL("App-prefs:")
    }

    @discardableResult
    private func openURL(_ urlString: String) -> Bool {
        guard let url = URL(string: urlString) else { return false }
        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
            return true
        }
        // Fallback to generic settings
        if let fallback = URL(string: UIApplication.openSettingsURLString),
           UIApplication.shared.canOpenURL(fallback) {
            UIApplication.shared.open(fallback, options: [:], completionHandler: nil)
            return true
        }
        return false
    }
}